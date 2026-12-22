package services

import (
	"bytes"
	"encoding/binary"
	"hash/crc32"
	"image"
	"image/jpeg"
	"image/png"
	"testing"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func TestDecodeAndResizeImage(t *testing.T) {
	var buf bytes.Buffer
	require.NoError(t, png.Encode(&buf, image.NewRGBA(image.Rect(0, 0, 2160, 3000))))

	out, format, err := NewImageResizer().DecodeAndResizeImage(buf.Bytes(), 1080)
	require.NoError(t, err)
	assert.Equal(t, "png", format)
	config, _, err := image.DecodeConfig(bytes.NewReader(out))
	require.NoError(t, err)
	assert.Equal(t, 1080, config.Width)
	assert.Equal(t, 1500, config.Height)
}

func TestDecodeAndResizeImageRejectsHugeDimensions(t *testing.T) {
	var buf bytes.Buffer
	require.NoError(t, png.Encode(&buf, image.NewGray(image.Rect(0, 0, 1, 1))))
	data := buf.Bytes()
	// Claim 50000x50000 pixels in the PNG header and fix its checksum
	binary.BigEndian.PutUint32(data[16:], 50000)
	binary.BigEndian.PutUint32(data[20:], 50000)
	binary.BigEndian.PutUint32(data[29:], crc32.ChecksumIEEE(data[12:29]))

	_, _, err := NewImageResizer().DecodeAndResizeImage(data, 1080)
	assert.ErrorContains(t, err, "too large")
}

func TestDecodeAndResizeLandscapeJPEG(t *testing.T) {
	var buf bytes.Buffer
	require.NoError(t, jpeg.Encode(&buf, image.NewRGBA(image.Rect(0, 0, 3000, 2160)), nil))
	out, format, err := NewImageResizer().DecodeAndResizeImage(buf.Bytes(), 1080)
	require.NoError(t, err)
	assert.Equal(t, "jpeg", format)
	config, _, err := image.DecodeConfig(bytes.NewReader(out))
	require.NoError(t, err)
	assert.Equal(t, 1500, config.Width)
	assert.Equal(t, 1080, config.Height)
}

func TestDecodeAndResizeRejectsUnknownFormats(t *testing.T) {
	_, _, err := NewImageResizer().DecodeAndResizeImage([]byte("not an image"), 1080)
	assert.Error(t, err)
}
