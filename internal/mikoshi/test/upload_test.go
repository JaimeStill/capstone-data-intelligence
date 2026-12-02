package mikoshi_test

import (
	"bytes"
	"crypto/sha256"
	"encoding/hex"
	"net/http"
	"os"
	"path/filepath"
	"strings"
	"testing"

	"github.com/JaimeStill/capstone-data-intelligence/internal/mikoshi"
	"github.com/standards-lab/go-web-sdk/upload"
)

const pdfFixture = "testdata/sample.pdf"

func uploader(m *fakeMikoshi, chunk int64) mikoshi.Uploader {
	return mikoshi.Uploader{
		Client: upload.Client{HTTP: http.DefaultClient, Attempts: 1, Delay: 0, ChunkSize: chunk},
		Base:   m.url + "/",
	}
}

func readFixture(t *testing.T, path string) []byte {
	t.Helper()
	b, err := os.ReadFile(path)
	if err != nil {
		t.Fatal(err)
	}
	return b
}

func TestUploadSendsTheFileInChunks(t *testing.T) {
	m := newMikoshi(t, 1<<20)
	want := readFixture(t, pdfFixture)
	const chunk = 8
	answer, err := uploader(m, chunk).Upload(t.Context(), pdfFixture, "Report.pdf")
	if err != nil {
		t.Fatal(err)
	}
	if answer.Status != http.StatusCreated {
		t.Errorf("status = %d, want 201", answer.Status)
	}
	if got, want := m.appendCount(), (len(want)+chunk-1)/chunk; got != want {
		t.Errorf("appends = %d, want %d", got, want)
	}
	files, contents := m.completed()
	if len(files) != 1 {
		t.Fatalf("completions = %d, want 1", len(files))
	}
	if !bytes.Equal(contents[0], want) {
		t.Errorf("Mikoshi received %q, want %q", contents[0], want)
	}
	sum := sha256.Sum256(want)
	f := files[0]
	if f.Name != "Report.pdf" || f.MediaType != "application/pdf" || f.Digest != hex.EncodeToString(sum[:]) {
		t.Errorf("Mikoshi kept name %q, type %q, digest %s; want Report.pdf, application/pdf, %x", f.Name, f.MediaType, f.Digest, sum)
	}
	it := decodeItem(t, answer.Item)
	if it.Name != "Report.pdf" || it.Size != int64(len(want)) {
		t.Errorf("item = %+v, want Report.pdf of %d bytes", it, len(want))
	}
}

func TestUploadNamesTheItemByTheFileByDefault(t *testing.T) {
	m := newMikoshi(t, 1<<20)
	answer, err := uploader(m, 0).Upload(t.Context(), pdfFixture, "")
	if err != nil {
		t.Fatal(err)
	}
	if it := decodeItem(t, answer.Item); it.Name != "sample.pdf" {
		t.Errorf("name = %q, want sample.pdf", it.Name)
	}
}

func TestUploadAnswersTheExistingItem(t *testing.T) {
	m := newMikoshi(t, 1<<20)
	u := uploader(m, 0)
	first, err := u.Upload(t.Context(), pdfFixture, "a.pdf")
	if err != nil {
		t.Fatal(err)
	}
	second, err := u.Upload(t.Context(), pdfFixture, "a.pdf")
	if err != nil {
		t.Fatal(err)
	}
	if first.Status != http.StatusCreated || second.Status != http.StatusOK {
		t.Errorf("statuses = %d, %d; want 201, 200", first.Status, second.Status)
	}
	if !bytes.Equal(first.Item, second.Item) {
		t.Errorf("the second answer's item %s differs from the first's %s", second.Item, first.Item)
	}
	renamed, err := u.Upload(t.Context(), pdfFixture, "b.pdf")
	if err != nil {
		t.Fatal(err)
	}
	if renamed.Status != http.StatusCreated {
		t.Errorf("the same content under another name answered %d, want 201", renamed.Status)
	}
}

func TestUploadRefusedAtCompletion(t *testing.T) {
	m := newMikoshi(t, 1<<20)
	m.refuse(http.StatusUnprocessableEntity)
	_, err := uploader(m, 0).Upload(t.Context(), pdfFixture, "")
	if err == nil {
		t.Fatal("a refused upload returned no error")
	}
	for _, want := range []string{"422 Unprocessable Entity", "the item is refused"} {
		if !strings.Contains(err.Error(), want) {
			t.Errorf("error %q does not name %q", err, want)
		}
	}
}

func TestUploadRefusedAtCreation(t *testing.T) {
	m := newMikoshi(t, 1<<20)
	u := uploader(m, 0)
	u.Base = m.url + "/elsewhere"
	_, err := u.Upload(t.Context(), pdfFixture, "")
	if err == nil || !strings.Contains(err.Error(), "404") {
		t.Errorf("error = %v, want one naming 404", err)
	}
}

func TestUploadOfAMissingFile(t *testing.T) {
	m := newMikoshi(t, 1<<20)
	_, err := uploader(m, 0).Upload(t.Context(), filepath.Join(t.TempDir(), "absent.pdf"), "")
	if !os.IsNotExist(err) {
		t.Errorf("error = %v, want a missing file", err)
	}
	if n := m.appendCount(); n != 0 {
		t.Errorf("appends = %d, want none", n)
	}
}
