// Package mikoshi uploads one file to a Mikoshi as a file item, through the resumable upload
// Mikoshi serves under /api/uploads, draft-ietf-httpbis-resumable-upload-16 as go-web-sdk's
// upload client speaks it.
//
//   - [Uploader] sends a file under a name, with the Content-Type docproc's route package gives
//     it, and returns Mikoshi's [Answer], the status and the item it answers with.
//   - [Run] is the dataset-upload command's whole behavior over its arguments and output
//     streams, appending at most [ChunkSize] at a time.
package mikoshi
