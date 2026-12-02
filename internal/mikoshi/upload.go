// Package mikoshi uploads one file to a Mikoshi as a file item, through the resumable upload
// Mikoshi serves under /api/uploads, draft-ietf-httpbis-resumable-upload-16 as go-web-sdk's
// upload client speaks it. [Uploader] sends the file under a name, with the media type
// [MediaType] gives it, and returns the item Mikoshi answers with; [Run] is the dataset-upload
// command's whole behavior over its arguments and output streams.
package mikoshi

import (
	"context"
	"errors"
	"fmt"
	"io"
	"io/fs"
	"net/http"
	"os"
	"path/filepath"
	"strings"

	"github.com/standards-lab/go-web-sdk/upload"
)

const uploadsPath = "/api/uploads"

// Uploader uploads files to the Mikoshi at Base, its base URL, such as http://localhost:5000,
// through Client, whose fields [upload.Client.Create] requires.
type Uploader struct {
	Client upload.Client
	Base   string
}

// Answer is the final response Mikoshi gave a completed upload: its Status, 201 (Created) for a
// new item or 200 (OK) for an existing item with the same content and name, and Item, the item
// as the response's JSON body carries it, byte for byte.
type Answer struct {
	Status int
	Item   []byte
}

// Upload sends the file at path to the Mikoshi as a file item named name, or the file's base
// name when name is empty, with the Content-Type [MediaType] gives the file under that name. It
// returns Mikoshi's [Answer] when Mikoshi answers 201 or 200, and otherwise an error naming the
// status, or the failure, that ended the upload, after cancelling an upload it created.
func (u Uploader) Upload(ctx context.Context, path, name string) (Answer, error) {
	f, err := os.Open(path)
	if err != nil {
		return Answer{}, err
	}
	defer func() { _ = f.Close() }()
	info, err := f.Stat()
	if err != nil {
		return Answer{}, err
	}
	if name == "" {
		name = filepath.Base(path)
	}
	mediaType, err := MediaType(f, info.Size(), name)
	if err != nil {
		return Answer{}, fmt.Errorf("the media type of %s: %w", path, err)
	}
	target := strings.TrimRight(u.Base, "/") + uploadsPath
	resource, err := u.Client.Create(ctx, target, mediaType, name, f)
	if err != nil {
		return Answer{}, err
	}
	answer, err := finish(ctx, resource)
	if err != nil {
		if cancelErr := resource.Cancel(ctx); cancelErr != nil && !errors.Is(cancelErr, fs.ErrNotExist) {
			err = errors.Join(err, cancelErr)
		}
		return Answer{}, err
	}
	return answer, nil
}

func finish(ctx context.Context, resource *upload.Resource) (Answer, error) {
	res, err := resource.Send(ctx)
	if err != nil {
		return Answer{}, err
	}
	defer func() { _ = res.Body.Close() }()
	body, err := io.ReadAll(res.Body)
	if err != nil {
		return Answer{}, fmt.Errorf("the completion's %s body from %s: %w", res.Status, resource.Location(), err)
	}
	switch res.StatusCode {
	case http.StatusCreated, http.StatusOK:
		return Answer{Status: res.StatusCode, Item: body}, nil
	}
	reason := strings.TrimSpace(string(body))
	if reason == "" {
		return Answer{}, fmt.Errorf("the completion at %s answered %s", resource.Location(), res.Status)
	}
	return Answer{}, fmt.Errorf("the completion at %s answered %s: %s", resource.Location(), res.Status, reason)
}
