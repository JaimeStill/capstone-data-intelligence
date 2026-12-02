package mikoshi_test

import (
	"os"
	"testing"

	"github.com/JaimeStill/capstone-data-intelligence/internal/mikoshi"
)

func TestMediaType(t *testing.T) {
	cases := []struct {
		fixture, name, want string
	}{
		{"sample.pdf", "sample.pdf", "application/pdf"},
		{"sample.jpg", "sample.jpg", "image/jpeg"},
		{"sample.heic", "sample.heic", "image/heic"},
		{"sample.one", "sample.one", "application/onenote"},
		{"sample.msg", "sample.msg", "application/vnd.ms-outlook"},
		{"sample.zip", "sample.zip", "application/zip"},
		{"sample.mp4", "sample.mp4", "video/mp4"},
		{"sample.ogg", "sample.ogg", "audio/ogg"},
		{"sample.mkv", "sample.mkv", "video/x-matroska"},
		{"sample.docx", "sample.docx", "application/vnd.openxmlformats-officedocument.wordprocessingml.document"},
		{"sample.pptx", "sample.pptx", "application/vnd.openxmlformats-officedocument.presentationml.presentation"},
		{"sample.xlsx", "sample.xlsx", "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"},
		{"sample.txt", "sample.txt", "text/plain"},
		{"sample.bin", "sample.bin", "application/octet-stream"},
		{"sample.eml", "note.txt", "message/rfc822"},
		{"sample.pdf", "misnamed.docx", "application/pdf"},
		{"sample.docx", "sample.zip", "application/zip"},
		{"sample.zip", "SAMPLE.XLSX", "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"},
		{"sample.msg", "sample.doc", "application/msword"},
		{"sample.msg", "sample.bin", "application/x-ole-storage"},
		{"sample.txt", "sample.pdf", "text/plain"},
	}
	for _, c := range cases {
		t.Run(c.fixture+" as "+c.name, func(t *testing.T) {
			f, err := os.Open("testdata/" + c.fixture)
			if err != nil {
				t.Fatal(err)
			}
			defer func() { _ = f.Close() }()
			info, err := f.Stat()
			if err != nil {
				t.Fatal(err)
			}
			got, err := mikoshi.MediaType(f, info.Size(), c.name)
			if err != nil {
				t.Fatal(err)
			}
			if got != c.want {
				t.Errorf("MediaType = %q, want %q", got, c.want)
			}
		})
	}
}
