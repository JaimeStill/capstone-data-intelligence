// Command dataset-upload uploads one file to a Mikoshi as a file item, through the resumable
// upload, and prints the item Mikoshi answers with. See [mikoshi.Run] for its flags and exit
// codes.
//
// usage: dataset-upload -file <path> [-url <URL>] [-name <name>]
package main

import (
	"context"
	"os"
	"os/signal"
	"syscall"

	"github.com/JaimeStill/capstone-data-intelligence/internal/mikoshi"
)

func main() {
	ctx, stop := signal.NotifyContext(context.Background(), os.Interrupt, syscall.SIGTERM)
	code := mikoshi.Run(ctx, os.Args[1:], os.Stdout, os.Stderr)
	stop()
	os.Exit(code)
}
