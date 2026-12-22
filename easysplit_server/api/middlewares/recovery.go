package middlewares

import (
	"fmt"
	"net/http"
	"runtime/debug"

	"easysplit_server/logger"

	"github.com/gin-gonic/gin"
	"github.com/sirupsen/logrus"
)

// Recovery answers a panic with the same error body as every other failure.
// The app decodes each response as JSON, so an empty 500 is a second error.
func Recovery() gin.HandlerFunc {
	return gin.CustomRecoveryWithWriter(nil, func(c *gin.Context, recovered any) {
		logger.Log.WithFields(logrus.Fields{
			"error":      fmt.Sprint(recovered),
			"session_id": c.GetHeader("Session-ID"),
			"stack":      string(debug.Stack()),
		}).Error("Panic recovered")
		c.AbortWithStatusJSON(http.StatusInternalServerError, gin.H{
			"error":        "Internal server error",
			"error_code":   "INTERNAL_ERROR",
			"error_detail": "unexpected error",
		})
	})
}
