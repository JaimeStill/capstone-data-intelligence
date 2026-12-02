package mikoshi

import (
	"io"
	"maps"

	"github.com/standards-lab/docproc/route"
)

const (
	textPlain   = "text/plain"
	octetStream = "application/octet-stream"
)

var kindTypes = map[route.Kind]string{
	route.PDF:         "application/pdf",
	route.PNG:         "image/png",
	route.JPEG:        "image/jpeg",
	route.GIF:         "image/gif",
	route.BMP:         "image/bmp",
	route.TIFF:        "image/tiff",
	route.EMF:         "image/emf",
	route.WMF:         "image/wmf",
	route.SVG:         "image/svg+xml",
	route.HEIC:        "image/heic",
	route.WebP:        "image/webp",
	route.AVIF:        "image/avif",
	route.ZIP:         "application/zip",
	route.OLE2:        "application/x-ole-storage",
	route.ODF:         "application/zip",
	route.RTF:         "application/rtf",
	route.WordPerfect: "application/vnd.wordperfect",
	route.PST:         "application/vnd.ms-outlook-pst",
	route.OST:         "application/vnd.ms-outlook-pst",
	route.Mbox:        "application/mbox",
	route.OneStore:    "application/onenote",
	route.MSCF:        "application/vnd.ms-cab-compressed",
	route.WAV:         "audio/wav",
	route.FLAC:        "audio/flac",
	route.MP3:         "audio/mpeg",
	route.Ogg:         "audio/ogg",
	route.M4A:         "audio/mp4",
	route.MP4:         "video/mp4",
	route.MKV:         "video/x-matroska",
	route.WebM:        "video/webm",
	route.AVI:         "video/x-msvideo",
	route.MPEGPS:      "video/mpeg",
	route.OggVideo:    "video/ogg",
	route.Gzip:        "application/gzip",
	route.Zstd:        "application/zstd",
	route.SevenZip:    "application/x-7z-compressed",
	route.Tar:         "application/x-tar",
	route.RAR4:        "application/vnd.rar",
	route.RAR5:        "application/vnd.rar",
	route.XZ:          "application/x-xz",
	route.Bzip2:       "application/x-bzip2",
	route.PE:          "application/vnd.microsoft.portable-executable",
	route.ELF:         "application/x-executable",
	route.MachO:       "application/x-mach-binary",
	route.Shebang:     textPlain,
	route.UTF8BOM:     textPlain,
	route.UTF16BOM:    textPlain,
	route.UTF32BOM:    textPlain,
}

var ooxmlTypes = map[string]string{
	".docx": "application/vnd.openxmlformats-officedocument.wordprocessingml.document",
	".docm": "application/vnd.ms-word.document.macroEnabled.12",
	".dotx": "application/vnd.openxmlformats-officedocument.wordprocessingml.template",
	".dotm": "application/vnd.ms-word.template.macroEnabled.12",
	".xlsx": "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
	".xlsm": "application/vnd.ms-excel.sheet.macroEnabled.12",
	".xltx": "application/vnd.openxmlformats-officedocument.spreadsheetml.template",
	".xltm": "application/vnd.ms-excel.template.macroEnabled.12",
	".xlsb": "application/vnd.ms-excel.sheet.binary.macroEnabled.12",
	".pptx": "application/vnd.openxmlformats-officedocument.presentationml.presentation",
	".pptm": "application/vnd.ms-powerpoint.presentation.macroEnabled.12",
	".potx": "application/vnd.openxmlformats-officedocument.presentationml.template",
	".potm": "application/vnd.ms-powerpoint.template.macroEnabled.12",
	".ppsx": "application/vnd.openxmlformats-officedocument.presentationml.slideshow",
}

var zipTypes = with(ooxmlTypes, map[string]string{
	".zip": "application/zip",
	".odt": "application/vnd.oasis.opendocument.text",
	".ods": "application/vnd.oasis.opendocument.spreadsheet",
	".odp": "application/vnd.oasis.opendocument.presentation",
	".odg": "application/vnd.oasis.opendocument.graphics",
})

var containerTypes = map[route.Kind]map[string]string{
	route.ZIP: zipTypes,
	route.ODF: zipTypes,
	route.OLE2: with(ooxmlTypes, map[string]string{
		".doc": "application/msword",
		".dot": "application/msword",
		".xls": "application/vnd.ms-excel",
		".xlt": "application/vnd.ms-excel",
		".ppt": "application/vnd.ms-powerpoint",
		".pps": "application/vnd.ms-powerpoint",
		".pot": "application/vnd.ms-powerpoint",
		".msg": "application/vnd.ms-outlook",
	}),
}

func with(base, more map[string]string) map[string]string {
	m := maps.Clone(base)
	maps.Copy(m, more)
	return m
}

// MediaType returns the Content-Type an upload of content r holds, size bytes, carries under
// name. docproc's [route.Identify] names the content's [route.Kind] by its signature, and the
// Kind decides the type. Within a ZIP, an ODF package, or an OLE2 compound file, name's
// extension, by [route.Ext], decides it first: an OOXML, OpenDocument, or legacy office type,
// application/vnd.ms-outlook for .msg, or application/zip for .zip. Content of no known
// signature takes the route [route.At] gives it: text/plain for [route.Text], message/rfc822 for
// [route.Nested], and application/octet-stream for [route.Unrouted]. It returns an error only
// for r's own.
func MediaType(r io.ReaderAt, size int64, name string) (string, error) {
	head := make([]byte, min(size, route.HeadLen))
	if _, err := r.ReadAt(head, 0); err != nil && err != io.EOF {
		return "", err
	}
	kind := route.Identify(head)
	if t, ok := containerTypes[kind][route.Ext(name)]; ok {
		return t, nil
	}
	if t, ok := kindTypes[kind]; ok {
		return t, nil
	}
	routed, _, err := route.At(r, size, head, name, "")
	if err != nil {
		return "", err
	}
	switch routed {
	case route.Text:
		return textPlain, nil
	case route.Nested:
		return "message/rfc822", nil
	}
	return octetStream, nil
}
