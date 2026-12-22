package middlewares

import (
	"fmt"
	"net/http"

	"github.com/gin-gonic/gin"
)

// MaxUploadBytes is far above what the app sends: it compresses photos first.
const MaxUploadBytes int64 = 32 << 20

// RequestBodyLimit rejects bodies over maxBytes. A body without a declared
// length is cut off at the limit instead, which fails the form parsing.
func RequestBodyLimit(maxBytes int64) gin.HandlerFunc {
	return func(c *gin.Context) {
		if c.Request.ContentLength > maxBytes {
			c.AbortWithStatusJSON(http.StatusRequestEntityTooLarge, gin.H{
				"error":        "File is too large",
				"error_code":   "FILE_TOO_LARGE",
				"error_detail": fmt.Sprintf("request body exceeds %d bytes", maxBytes),
			})
			return
		}
		c.Request.Body = http.MaxBytesReader(c.Writer, c.Request.Body, maxBytes)
		c.Next()
	}
}
