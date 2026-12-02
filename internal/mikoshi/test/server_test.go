package mikoshi_test

import (
	"encoding/json"
	"io"
	"log/slog"
	"net/http"
	"net/http/httptest"
	"sync"
	"testing"
	"time"

	"github.com/standards-lab/go-web-sdk"
	"github.com/standards-lab/go-web-sdk/upload"
)

type item struct {
	ID        string `json:"id"`
	Type      string `json:"type"`
	Name      string `json:"name"`
	MediaType string `json:"media_type"`
	SHA256    string `json:"sha256"`
	Size      int64  `json:"size"`
}

type fakeMikoshi struct {
	t        *testing.T
	url      string
	mu       sync.Mutex
	items    map[string][]byte
	files    []upload.File
	contents [][]byte
	appends  int
	refusal  int
}

func newMikoshi(t *testing.T, limit int64) *fakeMikoshi {
	t.Helper()
	m := &fakeMikoshi{t: t, items: map[string][]byte{}}
	h := upload.Handler{
		Store:    upload.NewMemoryStore(),
		Transfer: web.NewTransfer(limit, 1<<20, time.Second),
		Lifetime: time.Hour,
		Complete: m.complete,
		Logger:   slog.New(slog.DiscardHandler),
	}
	api := web.NewGroup("/api")
	api.Mount(h.Routes("/uploads"))
	module := web.NewModule(api)
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if r.Method == http.MethodPatch {
			m.mu.Lock()
			m.appends++
			m.mu.Unlock()
		}
		module.ServeHTTP(w, r)
	}))
	t.Cleanup(srv.Close)
	m.url = srv.URL
	return m
}

func (m *fakeMikoshi) complete(w http.ResponseWriter, _ *http.Request, f upload.File, content io.Reader) error {
	b, err := io.ReadAll(content)
	if err != nil {
		return err
	}
	m.mu.Lock()
	defer m.mu.Unlock()
	m.files = append(m.files, f)
	m.contents = append(m.contents, b)
	if m.refusal != 0 {
		w.Header().Set("Content-Type", "application/problem+json")
		w.WriteHeader(m.refusal)
		_, _ = w.Write([]byte(`{"title":"the item is refused"}`))
		return nil
	}
	key := f.Digest + "\x00" + f.Name
	status := http.StatusOK
	body, ok := m.items[key]
	if !ok {
		body, err = json.Marshal(item{ID: f.ID, Type: "file", Name: f.Name, MediaType: f.MediaType, SHA256: f.Digest, Size: f.Length})
		if err != nil {
			return err
		}
		body = append(body, '\n')
		m.items[key] = body
		status = http.StatusCreated
	}
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(status)
	_, _ = w.Write(body)
	return nil
}

func (m *fakeMikoshi) refuse(status int) {
	m.mu.Lock()
	defer m.mu.Unlock()
	m.refusal = status
}

func (m *fakeMikoshi) appendCount() int {
	m.mu.Lock()
	defer m.mu.Unlock()
	return m.appends
}

func (m *fakeMikoshi) completed() ([]upload.File, [][]byte) {
	m.mu.Lock()
	defer m.mu.Unlock()
	return append([]upload.File(nil), m.files...), append([][]byte(nil), m.contents...)
}

func decodeItem(t *testing.T, b []byte) item {
	t.Helper()
	var it item
	if err := json.Unmarshal(b, &it); err != nil {
		t.Fatalf("the item %q is not JSON: %v", b, err)
	}
	return it
}
