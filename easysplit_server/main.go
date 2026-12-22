package main

import (
	"context"
	"errors"
	"net/http"
	"os"
	"os/signal"
	"syscall"
	"time"

	"easysplit_server/api"
	"easysplit_server/config"
	"easysplit_server/logger"

	"github.com/gin-gonic/gin"
)

const (
	readHeaderTimeout = 10 * time.Second
	// shutdownTimeout lets running scans finish. It stays below the 30s that
	// Kubernetes waits by default before it kills a pod.
	shutdownTimeout = 25 * time.Second
)

func main() {
	// Initialize logger
	logger.InitLogger()

	// Load configuration
	config.LoadConfig()

	// Apply the log settings again, now that .env has been read
	logger.Configure()

	// Set Gin to release mode
	gin.SetMode(gin.ReleaseMode)

	server := newServer(":"+config.AppConfig.ServerPort, api.SetupRouter())

	go func() {
		logger.Log.Info("Starting the server on port:" + config.AppConfig.ServerPort)
		if err := server.ListenAndServe(); err != nil && !errors.Is(err, http.ErrServerClosed) {
			logger.Log.Fatalf("Failed to start server: %v", err)
		}
	}()

	// Graceful shutdown
	quit := make(chan os.Signal, 1)
	signal.Notify(quit, syscall.SIGINT, syscall.SIGTERM)
	<-quit
	logger.Log.Info("Shutting down server.")

	ctx, cancel := context.WithTimeout(context.Background(), shutdownTimeout)
	defer cancel()

	if err := server.Shutdown(ctx); err != nil {
		logger.Log.Error("Server forced to shutdown:", err)
	}

	logger.Log.Info("Server exiting")
}

func newServer(addr string, handler http.Handler) *http.Server {
	return &http.Server{
		Addr:              addr,
		Handler:           handler,
		ReadHeaderTimeout: readHeaderTimeout,
	}
}
