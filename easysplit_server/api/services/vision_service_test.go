package services

import (
	"bytes"
	"context"
	"io"
	"net"
	"testing"
	"time"

	"easysplit_server/logger"

	vision "cloud.google.com/go/vision/v2/apiv1"
	visionpb "cloud.google.com/go/vision/v2/apiv1/visionpb"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
	"google.golang.org/api/option"
	"google.golang.org/genproto/googleapis/rpc/status"
	"google.golang.org/grpc"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/credentials/insecure"
	grpcstatus "google.golang.org/grpc/status"
)

type fakeVision struct {
	visionpb.UnimplementedImageAnnotatorServer
	answer func(context.Context, *visionpb.BatchAnnotateImagesRequest) (*visionpb.BatchAnnotateImagesResponse, error)
}

func (f *fakeVision) BatchAnnotateImages(ctx context.Context, req *visionpb.BatchAnnotateImagesRequest) (*visionpb.BatchAnnotateImagesResponse, error) {
	return f.answer(ctx, req)
}

func newTestVision(t *testing.T, f *fakeVision) *VisionService {
	t.Helper()
	listener, err := net.Listen("tcp", "127.0.0.1:0")
	require.NoError(t, err)
	server := grpc.NewServer()
	visionpb.RegisterImageAnnotatorServer(server, f)
	go func() { _ = server.Serve(listener) }()
	t.Cleanup(server.Stop)

	conn, err := grpc.NewClient(listener.Addr().String(), grpc.WithTransportCredentials(insecure.NewCredentials()))
	require.NoError(t, err)
	client, err := vision.NewImageAnnotatorClient(context.Background(), option.WithGRPCConn(conn))
	require.NoError(t, err)
	t.Cleanup(func() { _ = client.Close() })
	return &VisionService{Client: client}
}

func TestDetectTextFromImage(t *testing.T) {
	one := func(r *visionpb.AnnotateImageResponse) *visionpb.BatchAnnotateImagesResponse {
		return &visionpb.BatchAnnotateImagesResponse{Responses: []*visionpb.AnnotateImageResponse{r}}
	}
	tests := []struct {
		name     string
		response *visionpb.BatchAnnotateImagesResponse
		err      error
		want     string
		wantErr  string
	}{
		{"first annotation is the full text", one(&visionpb.AnnotateImageResponse{TextAnnotations: []*visionpb.EntityAnnotation{
			{Description: "Soup 3.50"}, {Description: "Soup"}, {Description: "3.50"}}}), nil, "Soup 3.50", ""},
		{"photo without text", one(&visionpb.AnnotateImageResponse{}), nil, "", ""},
		{"error for this image", one(&visionpb.AnnotateImageResponse{Error: &status.Status{Code: 3, Message: "bad image"}}), nil, "", "bad image"},
		{"empty batch", &visionpb.BatchAnnotateImagesResponse{}, nil, "", "empty response"},
		{"request refused", nil, grpcstatus.Error(codes.PermissionDenied, "billing disabled"), "", "billing disabled"},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			service := newTestVision(t, &fakeVision{answer: func(_ context.Context, req *visionpb.BatchAnnotateImagesRequest) (*visionpb.BatchAnnotateImagesResponse, error) {
				assert.Equal(t, []byte("photo"), req.Requests[0].Image.Content)
				return tt.response, tt.err
			}})
			got, err := service.DetectTextFromImage(context.Background(), []byte("photo"))
			assert.Equal(t, tt.want, got)
			if tt.wantErr == "" {
				assert.NoError(t, err)
			} else {
				assert.ErrorContains(t, err, tt.wantErr)
			}
		})
	}
}

func TestDetectedTextIsNotLogged(t *testing.T) {
	var logs bytes.Buffer
	logger.Log.SetOutput(&logs)
	t.Cleanup(func() { logger.Log.SetOutput(io.Discard) })

	service := newTestVision(t, &fakeVision{answer: func(context.Context, *visionpb.BatchAnnotateImagesRequest) (*visionpb.BatchAnnotateImagesResponse, error) {
		return &visionpb.BatchAnnotateImagesResponse{Responses: []*visionpb.AnnotateImageResponse{
			{TextAnnotations: []*visionpb.EntityAnnotation{{Description: "SECRET-DISH"}}}}}, nil
	}})
	_, err := service.DetectTextFromImage(context.Background(), nil)
	require.NoError(t, err)
	assert.Contains(t, logs.String(), "text_length")
	assert.NotContains(t, logs.String(), "SECRET")
}

func TestDetectTextStopsWhenCancelled(t *testing.T) {
	service := newTestVision(t, &fakeVision{answer: func(ctx context.Context, _ *visionpb.BatchAnnotateImagesRequest) (*visionpb.BatchAnnotateImagesResponse, error) {
		<-ctx.Done()
		return nil, ctx.Err()
	}})
	ctx, cancel := context.WithTimeout(context.Background(), 50*time.Millisecond)
	defer cancel()
	start := time.Now()
	_, err := service.DetectTextFromImage(ctx, nil)
	assert.Error(t, err)
	assert.Less(t, time.Since(start), 5*time.Second)
}
