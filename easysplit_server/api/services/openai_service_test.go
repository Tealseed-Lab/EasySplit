package services

import (
	"context"
	"encoding/json"
	"io"
	"net/http"
	"net/http/httptest"
	"os"
	"testing"

	"easysplit_server/config"
	"easysplit_server/logger"

	"github.com/sashabaranov/go-openai"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func TestMain(m *testing.M) {
	logger.InitLogger()
	logger.Log.SetOutput(io.Discard)
	os.Exit(m.Run())
}

func TestParseOpenAIResponse(t *testing.T) {
	tests := []struct {
		name                           string
		items, charges, discounts      string
		total                          string
		wantService, wantGST, wantDisc string
	}{
		{"amounts that add up are kept", `[{"key":1,"name":"a","price":100}]`,
			`[{"key":1,"name":"GST","amount":9},{"key":2,"name":"Service Charge","amount":10}]`,
			`[{"key":1,"name":"Discount","amount":-5}]`, `114`, `10`, `9`, `-5`},
		{"positive discount becomes negative", `[{"key":1,"name":"a","price":100}]`, `[{"key":1,"name":"GST","amount":9}]`,
			`[{"key":1,"name":"Discount","amount":5}]`, `104`, `0`, `9`, `-5`},
		{"no discount is 0, not -0", `[{"key":1,"name":"a","price":10}]`, `[{"key":1,"name":"GST","amount":1}]`,
			`[{"key":1,"name":"Discount","amount":0}]`, `11`, `0`, `1`, `0`},
		{"no discount is 0, not -0, when amounts do not add up", `[{"key":1,"name":"a","price":10}]`, `[{"key":1,"name":"GST","amount":1}]`,
			`[{"key":1,"name":"Discount","amount":0}]`, `15`, `0`, `1`, `0`},
		{"missing entries are filled in", `[{"key":1,"name":"a","price":10}]`, `[]`, `[]`, `12`, `0`, `0`, `0`},
		{"repeated charges are added up", `[{"key":1,"name":"a","price":10}]`,
			`[{"key":1,"name":"Service Charge","amount":1},{"key":2,"name":"Service Charge","amount":2}]`, `[]`, `13`, `3`, `0`, `0`},
		{"items already equal the total", `[{"key":1,"name":"a","price":10}]`, `[{"key":1,"name":"GST","amount":1}]`,
			`[{"key":1,"name":"Discount","amount":-2}]`, `10`, `0`, `0`, `0`},
		{"items equal the total after float rounding", `[{"key":1,"name":"a","price":0.1},{"key":2,"name":"b","price":0.2}]`,
			`[{"key":1,"name":"GST","amount":0.02}]`, `[]`, `0.3`, `0`, `0`, `0`},
		{"charges are included in prices", `[{"key":1,"name":"a","price":10}]`, `[{"key":1,"name":"GST","amount":1}]`,
			`[{"key":1,"name":"Discount","amount":-2}]`, `8`, `0`, `0`, `-2`},
		{"discount is included in prices", `[{"key":1,"name":"a","price":10}]`,
			`[{"key":1,"name":"Service Charge","amount":1},{"key":2,"name":"GST","amount":0.5}]`,
			`[{"key":1,"name":"Discount","amount":-2}]`, `11.5`, `1`, `0.5`, `0`},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			in := `{"items":` + tt.items + `,"additional_charges":` + tt.charges + `,"additional_discounts":` + tt.discounts +
				`,"total":` + tt.total + `,"language":"en","restaurant":"R"}`
			var got map[string]interface{}
			require.NoError(t, ParseOpenAIResponse(in, &got, "https://img"))
			raw, err := json.Marshal(got)
			require.NoError(t, err)
			// Compared as text: JSONEq would treat -0 and 0 as equal
			assert.Contains(t, string(raw), `"additional_charges":[{"amount":`+tt.wantService+`,"key":1,"name":"Service Charge"},{"amount":`+tt.wantGST+`,"key":2,"name":"GST"}]`)
			assert.Contains(t, string(raw), `"additional_discounts":[{"amount":`+tt.wantDisc+`,"key":1,"name":"Discount"}]`)
			assert.Contains(t, string(raw), `"location":"https://img"`)
			assert.Contains(t, string(raw), `"total":`+tt.total)
		})
	}
}

func TestParseOpenAIResponseRejectsUnusableReplies(t *testing.T) {
	for _, in := range []string{``, `{"items":[`, `[]`, `null`, `"text"`} {
		var got map[string]interface{}
		assert.Error(t, ParseOpenAIResponse(in, &got, "loc"), "input %q", in)
	}
}

func TestParseOpenAIResponseWithoutTotal(t *testing.T) {
	var got map[string]interface{}
	require.NoError(t, ParseOpenAIResponse(`{"items":[]}`, &got, "loc"))
	assert.Len(t, got["additional_charges"], 2)
	assert.Len(t, got["additional_discounts"], 1)
}

func TestReceiptRequestParameters(t *testing.T) {
	encode := func(model string) map[string]interface{} {
		raw, err := json.Marshal(buildReceiptRequest(model, BuildOpenAIMessages("text")))
		require.NoError(t, err)
		var body map[string]interface{}
		require.NoError(t, json.Unmarshal(raw, &body))
		return body
	}

	classic := encode(config.DefaultOpenAIModel)
	assert.Equal(t, float64(2000), classic["max_tokens"])
	assert.InDelta(t, 0.1, classic["temperature"], 0.0001)
	assert.NotContains(t, classic, "max_completion_tokens")

	for _, model := range []string{"gpt-5", "gpt-6-luna"} {
		body := encode(model)
		assert.Equal(t, float64(8000), body["max_completion_tokens"], model)
		assert.NotContains(t, body, "max_tokens", model)
		assert.NotContains(t, body, "temperature", model)
	}
}

func TestCallOpenAIAPIRetries(t *testing.T) {
	tests := []struct {
		name      string
		status    int
		wantCalls int
	}{
		{"model was shut down", http.StatusNotFound, 1},
		{"bad key", http.StatusUnauthorized, 1},
		{"rate limited", http.StatusTooManyRequests, 2},
		{"server error", http.StatusInternalServerError, 2},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			calls := 0
			server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
				calls++
				w.WriteHeader(tt.status)
				_, _ = io.WriteString(w, `{"error":{"message":"no"}}`)
			}))
			defer server.Close()

			_, err := newTestOpenAI(server.URL).CallOpenAIAPI(context.Background(), "s", BuildOpenAIMessages("text"))
			assert.Error(t, err)
			assert.Equal(t, tt.wantCalls, calls)
		})
	}
}

func newTestOpenAI(url string) *OpenAIService {
	clientConfig := openai.DefaultConfig("test")
	clientConfig.BaseURL = url
	return &OpenAIService{Client: openai.NewClientWithConfig(clientConfig), Model: "gpt-4o"}
}

func TestCallOpenAIAPIReplies(t *testing.T) {
	tests := []struct {
		name, body, want string
		wantErr          bool
		wantCalls        int
	}{
		{"complete", `{"choices":[{"finish_reason":"stop","message":{"content":"{}"}}]}`, "{}", false, 1},
		{"cut off", `{"choices":[{"finish_reason":"length","message":{"content":"{\"items\":["}}]}`, `{"items":[`, false, 1},
		{"refused", `{"choices":[{"finish_reason":"stop","message":{"refusal":"no"}}]}`, "", false, 1},
		{"no choices", `{"choices":[]}`, "", true, 2},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			calls := 0
			server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
				calls++
				_, _ = io.WriteString(w, tt.body)
			}))
			defer server.Close()
			got, err := newTestOpenAI(server.URL).CallOpenAIAPI(context.Background(), "s", BuildOpenAIMessages("text"))
			assert.Equal(t, tt.wantErr, err != nil)
			assert.Equal(t, tt.want, got)
			assert.Equal(t, tt.wantCalls, calls)
		})
	}
}

func TestCallOpenAIAPIStopsWhenClientLeaves(t *testing.T) {
	ctx, cancel := context.WithCancel(context.Background())
	calls := 0
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
		calls++
		cancel()
		w.WriteHeader(http.StatusInternalServerError)
	}))
	defer server.Close()
	_, err := newTestOpenAI(server.URL).CallOpenAIAPI(ctx, "s", BuildOpenAIMessages("text"))
	assert.Error(t, err)
	assert.Equal(t, 1, calls, "a cancelled scan must not be retried")
}

func TestReceiptTextReachesTheModel(t *testing.T) {
	messages := BuildOpenAIMessages("Soup 3.50")
	require.Len(t, messages, 2)
	assert.Equal(t, "system", messages[0].Role)
	assert.Contains(t, messages[1].MultiContent[0].Text, "Soup 3.50")
}
