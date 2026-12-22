package controllers

import (
	"bytes"
	"context"
	"errors"
	"image"
	"image/jpeg"
	"io"
	"mime/multipart"
	"net/http"
	"net/http/httptest"
	"os"
	"runtime"
	"strings"
	"testing"
	"time"

	"easysplit_server/api/middlewares"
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

type fakeServices struct {
	text             string
	visionErr, s3Err error
	visionPanics     bool
	reply            string
	openAIErr        error
	openAIPanics     bool
	openAICalls      int
	seen, stored     []byte
}

func (f *fakeServices) UploadImage(_ context.Context, img io.Reader, _ string, _ string) (string, error) {
	f.stored, _ = io.ReadAll(img)
	return "https://bucket/uploads/1.jpeg", f.s3Err
}

func (f *fakeServices) DetectTextFromImage(_ context.Context, imageBytes []byte) (string, error) {
	f.seen = imageBytes
	if f.visionPanics {
		panic("vision")
	}
	return f.text, f.visionErr
}

func (f *fakeServices) CallOpenAIAPI(context.Context, string, []openai.ChatCompletionMessage) (string, error) {
	f.openAICalls++
	if f.openAIPanics {
		panic("openai")
	}
	return f.reply, f.openAIErr
}

func scan(t *testing.T, f *fakeServices, field string) *httptest.ResponseRecorder {
	t.Helper()
	return scanPhoto(t, f, field, []byte("image"))
}

func scanPhoto(t *testing.T, f *fakeServices, field string, photo []byte) *httptest.ResponseRecorder {
	t.Helper()
	router := gin.New()
	router.Use(middlewares.Recovery())
	router.POST("/scan", NewUploadController(f, f, f, services.NewImageResizer()).UploadAndProcessHandler)

	var body bytes.Buffer
	form := multipart.NewWriter(&body)
	part, err := form.CreateFormFile(field, "r.jpg")
	require.NoError(t, err)
	_, _ = part.Write(photo)
	require.NoError(t, form.Close())

	req := httptest.NewRequest(http.MethodPost, "/scan", &body)
	req.Header.Set("Content-Type", form.FormDataContentType())
	recorder := httptest.NewRecorder()
	router.ServeHTTP(recorder, req)
	return recorder
}

const goodReply = `{"items":[{"key":1,"name":"Soup","price":3.5}],"additional_charges":[{"key":1,"name":"GST","amount":0.3}],"additional_discounts":[],"total":3.8,"language":"en","restaurant":"Cafe"}`

// These bodies are the contract with released app versions. Adding a field is
// fine; changing or removing one is not. See docs/api-contract.md.
func TestResponseContract(t *testing.T) {
	tests := []struct {
		name   string
		f      *fakeServices
		field  string
		status int
		body   string
	}{
		{"success", &fakeServices{text: "x", reply: goodReply}, "receipt_image", 200,
			`{"data":{"items":[{"key":1,"name":"Soup","price":3.5}],
			"additional_charges":[{"key":1,"name":"Service Charge","amount":0},{"key":2,"name":"GST","amount":0.3}],
			"additional_discounts":[{"key":1,"name":"Discount","amount":0}],
			"total":3.8,"language":"en","restaurant":"Cafe","location":"https://bucket/uploads/1.jpeg"},
			"message":"Image processed successfully","location":"https://bucket/uploads/1.jpeg"}`},
		{"no text", &fakeServices{}, "receipt_image", 200,
			`{"data":{},"message":"No text detected","no_text_detected":true}`},
		{"vision failure looks like no text", &fakeServices{visionErr: errors.New("down")}, "receipt_image", 200,
			`{"data":{},"message":"No text detected","no_text_detected":true}`},
		{"vision panic looks like no text", &fakeServices{visionPanics: true}, "receipt_image", 200,
			`{"data":{},"message":"No text detected","no_text_detected":true}`},
		{"missing file", &fakeServices{}, "wrong_field", 400,
			`{"error":"Failed to get file from request","error_code":"FILE_UPLOAD_ERROR","error_detail":"http: no such file"}`},
		{"upload failure", &fakeServices{text: "x", s3Err: errors.New("s3")}, "receipt_image", 500,
			`{"error":"Failed to upload image to S3","error_code":"S3_UPLOAD_ERROR","error_detail":"s3"}`},
		{"openai failure", &fakeServices{text: "x", openAIErr: errors.New("ai")}, "receipt_image", 500,
			`{"error":"OpenAI API call failed","error_code":"OPENAI_API_ERROR","error_detail":"ai"}`},
		{"unusable reply", &fakeServices{text: "x", reply: `{"items":[`}, "receipt_image", 500,
			`{"error":"Failed to parse OpenAI response","error_code":"PARSE_RESPONSE_ERROR","error_detail":"response is not a valid JSON string"}`},
		{"panic still answers with JSON", &fakeServices{text: "x", openAIPanics: true}, "receipt_image", 500,
			`{"error":"Internal server error","error_code":"INTERNAL_ERROR","error_detail":"unexpected error"}`},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			got := scan(t, tt.f, tt.field)
			assert.Equal(t, tt.status, got.Code)
			assert.JSONEq(t, tt.body, got.Body.String())
		})
	}
}

func TestNoTextSkipsOpenAI(t *testing.T) {
	f := &fakeServices{}
	scan(t, f, "receipt_image")
	assert.Zero(t, f.openAICalls)
}

// When S3 fails, the handler returns without waiting for Vision. The Vision
// goroutine must still end, or every failed scan leaks one.
func TestFailedScansDoNotLeakGoroutines(t *testing.T) {
	before := runtime.NumGoroutine()
	for range 20 {
		scan(t, &fakeServices{text: "x", s3Err: errors.New("s3")}, "receipt_image")
	}
	// A plain loop: assert.Eventually starts goroutines of its own
	deadline := time.Now().Add(2 * time.Second)
	for runtime.NumGoroutine() > before && time.Now().Before(deadline) {
		time.Sleep(10 * time.Millisecond)
	}
	assert.LessOrEqual(t, runtime.NumGoroutine(), before)
}

func TestUploadLimit(t *testing.T) {
	router := gin.New()
	router.POST("/scan", middlewares.RequestBodyLimit(10), func(c *gin.Context) { c.Status(http.StatusOK) })

	recorder := httptest.NewRecorder()
	router.ServeHTTP(recorder, httptest.NewRequest(http.MethodPost, "/scan", strings.NewReader("12345678901")))
	assert.Equal(t, http.StatusRequestEntityTooLarge, recorder.Code)
	assert.Contains(t, recorder.Body.String(), `"error_code":"FILE_TOO_LARGE"`)

	recorder = httptest.NewRecorder()
	router.ServeHTTP(recorder, httptest.NewRequest(http.MethodPost, "/scan", strings.NewReader("1234567890")))
	assert.Equal(t, http.StatusOK, recorder.Code)
}

// paddedJPEG returns a valid photo of exactly size bytes. Decoders ignore what
// follows the end of the image.
func paddedJPEG(t *testing.T, size int) []byte {
	t.Helper()
	var buf bytes.Buffer
	require.NoError(t, jpeg.Encode(&buf, image.NewRGBA(image.Rect(0, 0, 1200, 1600)), nil))
	require.Less(t, buf.Len(), size)
	return append(buf.Bytes(), make([]byte, size-buf.Len())...)
}

func TestPhotoSizeDecidesWhatIsResized(t *testing.T) {
	tests := []struct {
		name                       string
		size                       int
		visionResized, s3IsResized bool
	}{
		{"500 KB", 500_000, false, false},
		{"just over 500 KB", 500_001, false, true},
		{"2 MB", 2_000_000, false, true},
		{"just over 2 MB", 2_000_001, true, true},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			f := &fakeServices{text: "x", reply: goodReply}
			photo := paddedJPEG(t, tt.size)
			require.Equal(t, http.StatusOK, scanPhoto(t, f, "receipt_image", photo).Code)
			assert.Equal(t, tt.visionResized, !bytes.Equal(photo, f.seen), "sent to Vision")
			assert.Equal(t, tt.s3IsResized, !bytes.Equal(photo, f.stored), "stored in S3")
		})
	}
}

func TestUnreadableLargePhoto(t *testing.T) {
	for _, size := range []int{600_000, 2_100_000} {
		got := scanPhoto(t, &fakeServices{text: "x"}, "receipt_image", make([]byte, size))
		assert.Equal(t, http.StatusInternalServerError, got.Code)
		assert.Contains(t, got.Body.String(), `"error_code":"IMAGE_RESIZE_ERROR"`)
	}
}
