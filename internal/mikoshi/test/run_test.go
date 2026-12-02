package mikoshi_test

import (
	"bytes"
	"net/http"
	"strings"
	"testing"

	"github.com/JaimeStill/capstone-data-intelligence/internal/mikoshi"
)

func run(t *testing.T, args ...string) (int, string, string) {
	t.Helper()
	var stdout, stderr bytes.Buffer
	code := mikoshi.Run(t.Context(), args, &stdout, &stderr)
	return code, stdout.String(), stderr.String()
}

func TestRunPrintsTheItem(t *testing.T) {
	m := newMikoshi(t, 16)
	code, stdout, stderr := run(t, "-url", m.url, "-file", pdfFixture, "-name", "Brief.pdf")
	if code != 0 {
		t.Fatalf("exit %d, stderr %q", code, stderr)
	}
	if it := decodeItem(t, []byte(stdout)); it.Name != "Brief.pdf" || it.MediaType != "application/pdf" {
		t.Errorf("item = %+v, want Brief.pdf as application/pdf", it)
	}
	if stderr != "" {
		t.Errorf("stderr = %q, want nothing", stderr)
	}
	if n := m.appendCount(); n < 2 {
		t.Errorf("appends = %d, want the 16-byte max-append-size to split the file", n)
	}
	code, again, _ := run(t, "-url", m.url, "-file", pdfFixture, "-name", "Brief.pdf")
	if code != 0 || again != stdout {
		t.Errorf("a second run: exit %d, stdout %q; want 0 and %q", code, again, stdout)
	}
}

func TestRunFailsOnARefusal(t *testing.T) {
	m := newMikoshi(t, 1<<20)
	m.refuse(http.StatusConflict)
	code, stdout, stderr := run(t, "-url", m.url, "-file", pdfFixture)
	if code != 1 {
		t.Errorf("exit %d, want 1", code)
	}
	if stdout != "" {
		t.Errorf("stdout = %q, want nothing", stdout)
	}
	if !strings.Contains(stderr, "409 Conflict") {
		t.Errorf("stderr %q does not name 409 Conflict", stderr)
	}
}

func TestRunRefusesUnusableArguments(t *testing.T) {
	for _, args := range [][]string{
		{},
		{"-file", pdfFixture, "extra"},
		{"-unknown"},
	} {
		code, stdout, stderr := run(t, args...)
		if code != 2 || stdout != "" || !strings.Contains(stderr, "usage: dataset-upload") {
			t.Errorf("%q: exit %d, stdout %q, stderr %q; want 2 and the usage on stderr", args, code, stdout, stderr)
		}
	}
}
