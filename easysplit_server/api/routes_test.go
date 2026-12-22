package api

import (
	"bytes"
	"context"
	"io"
	"mime/multipart"
	"net/http"
	"net/http/httptest"
	"os"
	"testing"

	"easysplit_server/api/controllers"
	"easysplit_server/api/services"
	"easysplit_server/logger"

	"github.com/gin-gonic/gin"
	"github.com/sashabaranov/go-openai"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func TestMain(m *testing.M) {
	gin.SetMode(gin.TestMode)
	logger.InitLogger()
	logger.Log.SetOutput(io.Discard)
	os.Exit(m.Run())
}

// fakeBackend stands in for S3, Vision and OpenAI.
type fakeBackend struct{}

const (
	secretText = "SECRET-DISH 98765.43"
	reply      = `{"items":[{"key":1,"name":"SECRET-DISH","price":98765.43}],"additional_charges":[],"additional_discounts":[],"total":98765.43,"language":"en","restaurant":"SECRET-CAFE"}`
)

func (fakeBackend) UploadImage(context.Context, io.Reader, string, string) (string, error) {
	return "https://bucket/1.jpeg", nil
}
func (fakeBackend) DetectTextFromImage(context.Context, []byte) (string, error) {
	return secretText, nil
}
func (fakeBackend) CallOpenAIAPI(context.Context, string, []openai.ChatCompletionMessage) (string, error) {
	return reply, nil
}

func testRouter() *gin.Engine {
	b := fakeBackend{}
	return newRouter(controllers.NewUploadController(b, b, b, services.NewImageResizer()))
}

func captureLogs(t *testing.T) *bytes.Buffer {
	var logs bytes.Buffer
	logger.Log.SetOutput(&logs)
	t.Cleanup(func() { logger.Log.SetOutput(io.Discard) })
	return &logs
}

func TestHealthRoutesStayOutOfTheLogs(t *testing.T) {
	logs := captureLogs(t)
	for _, path := range []string{"/", "/health"} {
		recorder := httptest.NewRecorder()
		testRouter().ServeHTTP(recorder, httptest.NewRequest(http.MethodGet, path, nil))
		assert.Equal(t, http.StatusOK, recorder.Code, path)
		assert.JSONEq(t, `{"status":"ok"}`, recorder.Body.String(), path)
	}
	assert.Empty(t, logs.String())
}

func TestScanRoute(t *testing.T) {
	logs := captureLogs(t)
	var body bytes.Buffer
	form := multipart.NewWriter(&body)
	part, err := form.CreateFormFile("receipt_image", "r.jpg")
	require.NoError(t, err)
	_, _ = part.Write([]byte("image"))
	require.NoError(t, form.Close())

	req := httptest.NewRequest(http.MethodPost, "/api/v1/receipts/process", &body)
	req.Header.Set("Content-Type", form.FormDataContentType())
	req.Header.Set("Session-ID", "session-1")
	req.Header.Set("X-Request-ID", "from-client")
	recorder := httptest.NewRecorder()
	testRouter().ServeHTTP(recorder, req)

	require.Equal(t, http.StatusOK, recorder.Code)
	assert.Contains(t, recorder.Body.String(), "SECRET-DISH")

	requestID := recorder.Header().Get("X-Request-ID")
	assert.NotEmpty(t, requestID)
	assert.NotEqual(t, "from-client", requestID, "the server makes its own request ID")
	assert.Contains(t, logs.String(), requestID)
	assert.Contains(t, logs.String(), "session-1")

	// AGENTS.md: never log receipt content
	assert.NotContains(t, logs.String(), "SECRET")
	assert.NotContains(t, logs.String(), "98765")
}

func TestScanRouteLimitsUploads(t *testing.T) {
	req := httptest.NewRequest(http.MethodPost, "/api/v1/receipts/process", http.NoBody)
	req.ContentLength = 32<<20 + 1
	recorder := httptest.NewRecorder()
	testRouter().ServeHTTP(recorder, req)
	assert.Equal(t, http.StatusRequestEntityTooLarge, recorder.Code)
}

func TestCORSPreflight(t *testing.T) {
	req := httptest.NewRequest(http.MethodOptions, "/api/v1/receipts/process", nil)
	req.Header.Set("Origin", "https://another-site.test")
	req.Header.Set("Access-Control-Request-Method", "POST")
	recorder := httptest.NewRecorder()
	testRouter().ServeHTTP(recorder, req)
	assert.Equal(t, http.StatusNoContent, recorder.Code)
	assert.Equal(t, "*", recorder.Header().Get("Access-Control-Allow-Origin"))
	assert.Contains(t, recorder.Header().Get("Access-Control-Allow-Headers"), "Session-Id")
}

func TestSetupRouterNeedsCredentials(t *testing.T) {
	for _, key := range []string{"S3_BUCKET_NAME", "AWS_REGION", "AWS_ACCESS_KEY_ID", "AWS_SECRET_ACCESS_KEY", "OPENAI_API_KEY", "GCP_CREDENTIALS"} {
		t.Setenv(key, "")
	}
	assert.Panics(t, func() { SetupRouter() })
}
