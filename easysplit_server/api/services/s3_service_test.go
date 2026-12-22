package services

import (
	"context"
	"io"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"

	"github.com/aws/aws-sdk-go/aws"
	"github.com/aws/aws-sdk-go/aws/credentials"
	"github.com/aws/aws-sdk-go/aws/session"
	"github.com/aws/aws-sdk-go/service/s3/s3manager"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func newTestS3(t *testing.T, handler http.HandlerFunc) *S3Service {
	t.Helper()
	server := httptest.NewServer(handler)
	t.Cleanup(server.Close)
	sess, err := session.NewSession(&aws.Config{
		Region:           aws.String("ap-southeast-1"),
		Endpoint:         aws.String(server.URL),
		S3ForcePathStyle: aws.Bool(true),
		MaxRetries:       aws.Int(0),
		Credentials:      credentials.NewStaticCredentials("id", "secret", ""),
	})
	require.NoError(t, err)
	return &S3Service{BucketName: "bucket", Uploader: s3manager.NewUploader(sess)}
}

func TestUploadImage(t *testing.T) {
	var got *http.Request
	var body string
	service := newTestS3(t, func(_ http.ResponseWriter, r *http.Request) {
		raw, _ := io.ReadAll(r.Body)
		got, body = r, string(raw)
	})

	location, err := service.UploadImage(context.Background(), strings.NewReader("photo"), "uploads/", "")
	require.NoError(t, err)
	assert.Equal(t, http.MethodPut, got.Method)
	assert.Regexp(t, `^/bucket/uploads/[0-9a-f-]{36}\.jpeg$`, got.URL.Path)
	assert.True(t, strings.HasSuffix(location, got.URL.Path), location)
	assert.Equal(t, "photo", body)
	assert.Equal(t, "image/jpeg", got.Header.Get("Content-Type"))
	// The app opens and shares this link without signing in
	assert.Equal(t, "public-read", got.Header.Get("X-Amz-Acl"))
	assert.Equal(t, "inline", got.Header.Get("Content-Disposition"))
}

func TestUploadImageFailure(t *testing.T) {
	service := newTestS3(t, func(w http.ResponseWriter, _ *http.Request) { w.WriteHeader(http.StatusForbidden) })
	location, err := service.UploadImage(context.Background(), strings.NewReader("photo"), "uploads/", "")
	assert.ErrorContains(t, err, "failed to upload image to S3")
	assert.Empty(t, location)
}
