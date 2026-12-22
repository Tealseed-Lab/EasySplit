package config

import (
	"io"
	"testing"
	"time"

	"easysplit_server/logger"

	"github.com/stretchr/testify/assert"
)

func TestOpenAISettings(t *testing.T) {
	logger.InitLogger()
	logger.Log.SetOutput(io.Discard)
	t.Chdir(t.TempDir())

	t.Setenv("OPENAI_MODEL", "")
	t.Setenv("OPENAI_TIMEOUT_SECONDS", "")
	LoadConfig()
	assert.Equal(t, DefaultOpenAIModel, AppConfig.OpenAIModel)
	assert.Equal(t, 30*time.Second, AppConfig.OpenAITimeout)

	t.Setenv("OPENAI_MODEL", "gpt-6-luna")
	t.Setenv("OPENAI_TIMEOUT_SECONDS", "45")
	LoadConfig()
	assert.Equal(t, "gpt-6-luna", AppConfig.OpenAIModel)
	assert.Equal(t, 45*time.Second, AppConfig.OpenAITimeout)

	t.Setenv("OPENAI_TIMEOUT_SECONDS", "soon")
	LoadConfig()
	assert.Equal(t, 30*time.Second, AppConfig.OpenAITimeout)
}
