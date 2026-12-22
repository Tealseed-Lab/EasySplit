package logger

import (
	"io"
	"os"
	"path/filepath"
	"time"

	"github.com/sirupsen/logrus"
)

var Log *logrus.Logger

// InitLogger sets up JSON logs on stdout. Field names are read by the log
// pipeline, so keep them stable.
func InitLogger() {
	Log = logrus.New()
	Log.SetOutput(os.Stdout)
	Log.SetFormatter(&logrus.JSONFormatter{
		TimestampFormat: "2006-01-02 15:04:05",
	})
	Log.SetLevel(levelFromEnv())
}

// Configure applies LOG_LEVEL and LOG_TO_FILE. Call it once after the .env
// file has been loaded.
func Configure() {
	Log.SetLevel(levelFromEnv())

	if os.Getenv("LOG_TO_FILE") != "true" {
		return
	}
	file, err := openLogFile("logs")
	if err != nil {
		Log.WithField("error", err.Error()).Warn("Cannot open a log file, logging to stdout only")
		return
	}
	Log.SetOutput(io.MultiWriter(file, os.Stdout))
}

// levelFromEnv uses LOG_LEVEL when it is valid. Otherwise it keeps the
// original rule: info when GIN_MODE is release, debug when it is not.
func levelFromEnv() logrus.Level {
	if level, err := logrus.ParseLevel(os.Getenv("LOG_LEVEL")); err == nil {
		return level
	}
	if os.Getenv("GIN_MODE") == "release" {
		return logrus.InfoLevel
	}
	return logrus.DebugLevel
}

func openLogFile(dir string) (*os.File, error) {
	if err := os.MkdirAll(dir, 0755); err != nil {
		return nil, err
	}
	name := "logs_" + time.Now().Format("20060102150405") + ".log"
	return os.OpenFile(filepath.Join(dir, name), os.O_CREATE|os.O_WRONLY|os.O_APPEND, 0600)
}
