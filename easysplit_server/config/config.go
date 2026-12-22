package config

import (
	"easysplit_server/logger"
	"os"
	"strconv"
	"time"

	"github.com/joho/godotenv"
)

const (
	// DefaultOpenAIModel keeps the behavior from before OPENAI_MODEL existed.
	// OpenAI shuts this model down on 2027-01-14: see docs/known-issues.md.
	DefaultOpenAIModel          = "gpt-4o-2024-08-06"
	defaultOpenAITimeoutSeconds = 30
)

type Config struct {
	ServerPort         string
	OpenAIAPIKey       string
	AWSAccessKeyID     string
	AWSSecretAccessKey string
	S3BucketName       string
	AWSRegion          string
	OpenAIModel        string
	OpenAITimeout      time.Duration // Per attempt; a failed call is retried once
	// Add other configuration fields as needed
}

var AppConfig Config

func LoadConfig() {

	// Load .env file only if it exists, for local development
	if _, err := os.Stat(".env"); err == nil {
		err := godotenv.Load()
		if err != nil {
			logger.Log.Warn("Warning: Error loading .env file")
		}
	} else {
		logger.Log.Warn("Warning: .env file not found, skipping")
	}

	AppConfig = Config{
		ServerPort:         getEnv("PORT", "8080"),
		OpenAIAPIKey:       getEnv("OPENAI_API_KEY", ""),
		AWSAccessKeyID:     getEnv("AWS_ACCESS_KEY_ID", ""),
		AWSSecretAccessKey: getEnv("AWS_SECRET_ACCESS_KEY", ""),
		S3BucketName:       getEnv("S3_BUCKET_NAME", ""),
		AWSRegion:          getEnv("AWS_REGION", ""),
		OpenAIModel:        getNonEmptyEnv("OPENAI_MODEL", DefaultOpenAIModel),
		OpenAITimeout:      getSecondsEnv("OPENAI_TIMEOUT_SECONDS", defaultOpenAITimeoutSeconds),
	}
}

// Helper function to read an environment variable or return a default value
func getEnv(key, defaultValue string) string {
	value, exists := os.LookupEnv(key)
	if !exists {
		return defaultValue
	}
	return value
}

// getNonEmptyEnv also uses the default for an empty value, which is what a
// deploy template sends for a variable nobody has set.
func getNonEmptyEnv(key, defaultValue string) string {
	if value := os.Getenv(key); value != "" {
		return value
	}
	return defaultValue
}

func getSecondsEnv(key string, defaultSeconds int) time.Duration {
	raw := os.Getenv(key)
	if raw == "" {
		return time.Duration(defaultSeconds) * time.Second
	}
	seconds, err := strconv.Atoi(raw)
	if err != nil || seconds <= 0 {
		logger.Log.WithField("key", key).Warn("Invalid number of seconds, using the default")
		seconds = defaultSeconds
	}
	return time.Duration(seconds) * time.Second
}
