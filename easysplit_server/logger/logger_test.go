package logger

import (
	"encoding/json"
	"os"
	"path/filepath"
	"testing"

	"github.com/sirupsen/logrus"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func TestLevelFromEnv(t *testing.T) {
	tests := []struct {
		logLevel, ginMode string
		want              logrus.Level
	}{
		{"", "", logrus.DebugLevel},
		{"", "debug", logrus.DebugLevel},
		{"", "release", logrus.InfoLevel},
		{"warn", "release", logrus.WarnLevel},
		{"error", "", logrus.ErrorLevel},
		{"loud", "release", logrus.InfoLevel},
	}
	for _, tt := range tests {
		t.Setenv("LOG_LEVEL", tt.logLevel)
		t.Setenv("GIN_MODE", tt.ginMode)
		assert.Equal(t, tt.want, levelFromEnv(), "%+v", tt)
	}
}

func TestLogFilesAreOptIn(t *testing.T) {
	t.Chdir(t.TempDir())

	t.Setenv("LOG_TO_FILE", "")
	InitLogger()
	Configure()
	assert.NoDirExists(t, "logs")

	t.Setenv("LOG_TO_FILE", "true")
	Configure()
	Log.WithField("session_id", "s1").Info("hello")
	files, err := filepath.Glob("logs/logs_*.log")
	require.NoError(t, err)
	require.Len(t, files, 1)

	raw, err := os.ReadFile(files[0])
	require.NoError(t, err)
	var line map[string]string
	require.NoError(t, json.Unmarshal(raw, &line))
	assert.Equal(t, "hello", line["msg"])
	assert.Equal(t, "info", line["level"])
	assert.Equal(t, "s1", line["session_id"])
	assert.NotEmpty(t, line["time"])
}
