package mikoshi

import (
	"context"
	"errors"
	"flag"
	"fmt"
	"io"
	"net/http"
	"time"

	"github.com/standards-lab/go-web-sdk/upload"
)

// ChunkSize is the most content one append of [Run]'s upload carries, Mikoshi's default
// max-append-size.
const ChunkSize = 4 << 20

// Run is the dataset-upload command over args, its arguments without the program name: it
// uploads the file -file names to the Mikoshi at -url, http://localhost:5000 unless given, as an
// [Uploader] with appends of at most [ChunkSize], under -name, the file's base name unless given.
// It writes the item Mikoshi answers with, its JSON body, to stdout and returns 0. On any other
// outcome it writes the reason to stderr and returns 1, or 2 for arguments it can't use, after
// the usage.
func Run(ctx context.Context, args []string, stdout, stderr io.Writer) int {
	fl := flag.NewFlagSet("dataset-upload", flag.ContinueOnError)
	fl.SetOutput(stderr)
	base := fl.String("url", "http://localhost:5000", "the Mikoshi's base `URL`")
	file := fl.String("file", "", "the `path` of the file to upload; required")
	name := fl.String("name", "", "the item's `name`; the file's base name unless given")
	fl.Usage = func() {
		_, _ = fmt.Fprintln(fl.Output(), "usage: dataset-upload -file <path> [-url <URL>] [-name <name>]")
		_, _ = fmt.Fprintln(fl.Output(), "Uploads one file to a Mikoshi as a file item and prints the item.")
		fl.PrintDefaults()
	}
	if err := fl.Parse(args); err != nil {
		if errors.Is(err, flag.ErrHelp) {
			return 0
		}
		return 2
	}
	switch {
	case *file == "":
		return usage(fl, "-file is required")
	case fl.NArg() > 0:
		return usage(fl, fmt.Sprintf("unexpected argument %q", fl.Arg(0)))
	}
	u := Uploader{
		Client: upload.Client{
			HTTP:      &http.Client{Timeout: 5 * time.Minute},
			Attempts:  5,
			Delay:     2 * time.Second,
			ChunkSize: ChunkSize,
		},
		Base: *base,
	}
	answer, err := u.Upload(ctx, *file, *name)
	if err != nil {
		_, _ = fmt.Fprintf(stderr, "dataset-upload: %v\n", err)
		return 1
	}
	if _, err := stdout.Write(answer.Item); err != nil {
		_, _ = fmt.Fprintf(stderr, "dataset-upload: write the item: %v\n", err)
		return 1
	}
	return 0
}

func usage(fl *flag.FlagSet, reason string) int {
	_, _ = fmt.Fprintf(fl.Output(), "dataset-upload: %s\n", reason)
	fl.Usage()
	return 2
}
