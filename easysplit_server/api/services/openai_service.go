package services

import (
	"context"
	"easysplit_server/api/utils"
	"easysplit_server/config"
	"encoding/json"
	"errors"
	"fmt"
	"math"
	"net/http"
	"os"
	"strings"
	"time"

	"easysplit_server/logger"

	"github.com/cenkalti/backoff/v4"
	"github.com/sashabaranov/go-openai"
	"github.com/sirupsen/logrus"
)

type OpenAIService struct {
	Client *openai.Client
	Model  string
}

func NewOpenAIService() *OpenAIService {
	apiKey := os.Getenv("OPENAI_API_KEY")
	if apiKey == "" {
		panic("OPENAI_API_KEY environment variable is not set")
	}

	httpClient := &http.Client{
		Timeout: config.AppConfig.OpenAITimeout,
		Transport: &http.Transport{
			MaxIdleConns:        100,
			MaxIdleConnsPerHost: 10,
			IdleConnTimeout:     90 * time.Second,
		},
	}

	clientConfig := openai.DefaultConfig(apiKey)
	clientConfig.HTTPClient = httpClient

	logger.Log.WithField("model", config.AppConfig.OpenAIModel).Info("Using OpenAI model")
	client := openai.NewClientWithConfig(clientConfig)
	return &OpenAIService{Client: client, Model: config.AppConfig.OpenAIModel}
}

func BuildOpenAIMessages(detectedText string) []openai.ChatCompletionMessage {
	userContent := []openai.ChatMessagePart{
		{
			Type: openai.ChatMessagePartTypeText,
			Text: utils.OpenAIChatReceiptTextWithDetectedWords + detectedText,
		},
	}

	return []openai.ChatCompletionMessage{
		{
			Role:    utils.OpenAIChatSystemRole,
			Content: utils.OpenAIChatSystemContent,
		},
		{
			Role:         utils.OpenAIChatUserRole,
			MultiContent: userContent,
		},
	}
}

// usesClassicParameters reports whether a model takes max_tokens and
// temperature. Newer models reject both and take max_completion_tokens.
func usesClassicParameters(model string) bool {
	return strings.HasPrefix(model, "gpt-4") || strings.HasPrefix(model, "gpt-3")
}

func buildReceiptRequest(model string, messages []openai.ChatCompletionMessage) openai.ChatCompletionRequest {
	req := openai.ChatCompletionRequest{
		Model:    model,
		Messages: messages,
		ResponseFormat: &openai.ChatCompletionResponseFormat{
			Type: openai.ChatCompletionResponseFormatTypeJSONSchema,
			JSONSchema: &openai.ChatCompletionResponseFormatJSONSchema{
				Name:        "ReceiptData",
				Description: "A structured JSON output of the receipt information",
				Schema:      &utils.OpenAIReceiptJSONSchema,
				Strict:      true,
			},
		},
	}
	if usesClassicParameters(model) {
		req.TopP = utils.OpenAIModelTopP
		req.Temperature = utils.OpenAIModelTemperature
		req.MaxTokens = utils.OpenAIModelMaxTokens
	} else {
		req.MaxCompletionTokens = utils.OpenAIModelMaxCompletionTokens
	}
	return req
}

// isPermanentOpenAIError reports errors that a retry cannot fix, such as a
// bad key or a model that was shut down.
func isPermanentOpenAIError(err error) bool {
	var apiErr *openai.APIError
	if !errors.As(err, &apiErr) {
		return false
	}
	switch apiErr.HTTPStatusCode {
	case http.StatusRequestTimeout, http.StatusConflict, http.StatusTooManyRequests:
		return false
	}
	return apiErr.HTTPStatusCode >= 400 && apiErr.HTTPStatusCode < 500
}

func (s *OpenAIService) CallOpenAIAPI(ctx context.Context, sessionID string, messages []openai.ChatCompletionMessage) (string, error) {
	var response string
	var attempt int

	operation := func() error {
		attempt++
		startTime := time.Now() // Capture the start time

		logger.Log.WithFields(logrus.Fields{
			"attempt":    attempt,
			"session_id": sessionID,
		}).Info("Calling OpenAI API")

		req := buildReceiptRequest(s.Model, messages)

		resp, err := s.Client.CreateChatCompletion(ctx, req)
		duration := time.Since(startTime)

		if err != nil {
			logger.Log.WithFields(logrus.Fields{
				"attempt":    attempt,
				"session_id": sessionID,
				"duration":   duration.Seconds(),
				"error":      err.Error(),
			}).Error("Error calling OpenAI API")
			wrapped := fmt.Errorf("error calling OpenAI API: %w", err)
			if isPermanentOpenAIError(err) {
				return backoff.Permanent(wrapped)
			}
			return wrapped
		}
		if len(resp.Choices) > 0 {
			choice := resp.Choices[0]
			response = choice.Message.Content

			// Incomplete content then fails to parse, like it always has. This
			// line says why.
			if choice.FinishReason != openai.FinishReasonStop || choice.Message.Refusal != "" {
				logger.Log.WithFields(logrus.Fields{
					"finish_reason": choice.FinishReason,
					"refused":       choice.Message.Refusal != "",
					"session_id":    sessionID,
				}).Warn("OpenAI response may be incomplete")
			}

			// Log the number of responses, attempt number, and token usage
			logger.Log.WithFields(logrus.Fields{
				"num_responses": len(resp.Choices),
				"attempt":       attempt,
				"session_id":    sessionID,
				"input_tokens":  resp.Usage.PromptTokens,
				"output_tokens": resp.Usage.CompletionTokens,
				"total_tokens":  resp.Usage.TotalTokens,
				"duration":      duration.Seconds(),
			}).Info("Successfully received response from OpenAI API")
			return nil
		}

		logger.Log.WithFields(logrus.Fields{
			"attempt":    attempt,
			"session_id": sessionID,
			"duration":   duration.Seconds(), // Log the duration in seconds
		}).Error("No choices returned from OpenAI API")
		return fmt.Errorf("no choices returned from OpenAI")
	}

	backoffPolicy := backoff.WithContext(backoff.WithMaxRetries(backoff.NewExponentialBackOff(), 1), ctx)
	err := backoff.Retry(operation, backoffPolicy)
	if err != nil {
		logger.Log.WithFields(logrus.Fields{
			"attempts":   attempt,
			"session_id": sessionID,
			"error":      err.Error(),
		}).Error("Final error after multiple attempts")
		return "", err
	}

	return response, nil
}

func ParseOpenAIResponse(response string, parsedResponse *map[string]interface{}, location string) error {
	// Check if response is a valid JSON string
	if !json.Valid([]byte(response)) {
		return errors.New("response is not a valid JSON string")
	}

	// The reply must be an object. Do not log it: it is someone's receipt
	if err := json.Unmarshal([]byte(response), parsedResponse); err != nil {
		return fmt.Errorf("response is not a JSON object: %w", err)
	}
	if *parsedResponse == nil {
		return errors.New("response is not a JSON object")
	}

	// Correct the `additional_charges` and `additional_discounts`
	correctResponse(*parsedResponse, location)

	return nil
}

// amountTolerance absorbs float rounding. It is below one cent.
const amountTolerance = 0.005

func sameAmount(a, b float64) bool {
	return math.Abs(a-b) < amountTolerance
}

// correctResponse rewrites the charges and discounts into the fixed shape the
// app expects: one "Service Charge", one "GST" and one "Discount" entry, with
// the discount never positive.
func correctResponse(receipt map[string]interface{}, location string) {
	receipt["location"] = location

	serviceCharge := sumByName(receipt["additional_charges"], "Service Charge")
	gst := sumByName(receipt["additional_charges"], "GST")
	discount := sumDiscounts(receipt["additional_discounts"])

	// Some receipts print charges or discounts that the item prices already
	// include. Drop whatever the printed total shows is counted twice.
	corrected := false
	if total, ok := receipt["total"].(float64); ok {
		items := sumField(receipt["items"], "price")
		hadExtras := serviceCharge != 0 || gst != 0 || discount != 0
		switch {
		case sameAmount(items, total):
			serviceCharge, gst, discount = 0, 0, 0
			corrected = hadExtras
		case sameAmount(items+discount, total):
			corrected = serviceCharge != 0 || gst != 0
			serviceCharge, gst = 0, 0
		case sameAmount(items+serviceCharge+gst, total):
			corrected = discount != 0
			discount = 0
		}

		// Amounts stay out of the logs; whether they add up is what we track
		logger.Log.WithFields(logrus.Fields{
			"items_count": countEntries(receipt["items"]),
			"corrected":   corrected,
			"reconciles":  sameAmount(items+serviceCharge+gst+discount, total),
		}).Info("Corrected OpenAI response")
	}

	receipt["additional_charges"] = []map[string]interface{}{
		{"key": 1, "name": "Service Charge", "amount": serviceCharge},
		{"key": 2, "name": "GST", "amount": gst},
	}
	receipt["additional_discounts"] = []map[string]interface{}{
		{"key": 1, "name": "Discount", "amount": discount},
	}
}

func countEntries(list interface{}) int {
	entries, _ := list.([]interface{})
	return len(entries)
}

// sumField adds up a numeric field over a decoded JSON array of objects.
func sumField(list interface{}, field string) float64 {
	var sum float64
	entries, _ := list.([]interface{})
	for _, entry := range entries {
		if object, ok := entry.(map[string]interface{}); ok {
			value, _ := object[field].(float64)
			sum += value
		}
	}
	return sum
}

func sumByName(list interface{}, name string) float64 {
	var sum float64
	entries, _ := list.([]interface{})
	for _, entry := range entries {
		if object, ok := entry.(map[string]interface{}); ok && object["name"] == name {
			amount, _ := object["amount"].(float64)
			sum += amount
		}
	}
	return sum
}

// sumDiscounts returns zero or a negative number, whichever sign the model
// used. Subtracting from zero avoids -0, which JSON would show as "-0".
func sumDiscounts(list interface{}) float64 {
	var sum float64
	entries, _ := list.([]interface{})
	for _, entry := range entries {
		if object, ok := entry.(map[string]interface{}); ok && object["name"] == "Discount" {
			amount, _ := object["amount"].(float64)
			sum = sum - math.Abs(amount)
		}
	}
	return sum
}
