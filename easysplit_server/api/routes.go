package api

import (
	"easysplit_server/api/controllers"
	"easysplit_server/api/middlewares"
	"easysplit_server/api/services"
	"time"

	"github.com/gin-contrib/cors"
	"github.com/gin-gonic/gin"
)

// SetupRouter connects to the external services and builds the router. It
// panics if a required credential is missing.
func SetupRouter() *gin.Engine {
	// Initialize services
	s3Service := services.NewS3Service()
	openAIService := services.NewOpenAIService()
	visionService := services.NewVisionService()
	imageResizer := services.NewImageResizer()

	uploadController := controllers.NewUploadController(s3Service, openAIService, visionService, imageResizer)

	return newRouter(uploadController)
}

func newRouter(uploadController *controllers.UploadController) *gin.Engine {
	router := gin.New()
	router.Use(middlewares.Recovery())
	router.MaxMultipartMemory = 32 << 20 // 32 MB

	// Health checks come before the request middleware, so probes stay out of
	// the logs. Load balancers call GET / unless told otherwise.
	router.GET("/", controllers.HealthCheck)
	router.GET("/health", controllers.HealthCheck)

	// Apply the request ID middleware
	router.Use(middlewares.RequestIDMiddleware())

	// Apply logging middleware
	router.Use(middlewares.LoggingMiddleware())

	// Apply CORS middleware
	router.Use(cors.New(cors.Config{
		AllowAllOrigins:  true,
		AllowMethods:     []string{"GET", "POST", "PUT", "DELETE"},
		AllowHeaders:     []string{"Origin", "Content-Type", "Authorization", "X-Request-ID", "Session-ID"},
		ExposeHeaders:    []string{"Content-Length", "X-Request-ID"},
		AllowCredentials: true,
		MaxAge:           12 * time.Hour,
	}))

	// Define routes
	routes_v1 := router.Group("/api/v1")
	{
		routes_v1.POST("/receipts/process", middlewares.RequestBodyLimit(middlewares.MaxUploadBytes), uploadController.UploadAndProcessHandler)
	}

	return router
}
