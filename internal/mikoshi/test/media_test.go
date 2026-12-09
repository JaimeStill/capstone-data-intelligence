package mikoshi_test

import (
	"encoding/json"
	"os"
	"path/filepath"
	"testing"
)

const datasetDir = "../../../dataset"

type datasetFile struct {
	id, name, sha256, want string
}

var datasetFiles = []datasetFile{
	{"eurlex-2011-833-en", "decision-2011-833-en.pdf", "a642f8ff846b15c795a8c0de284790a8bc7aecf59be0dc20c6785d4d52e41361", "application/pdf"},
	{"eurlex-2011-833-bg", "decision-2011-833-bg.pdf", "55da7e4b42d2a2101f6fca842639dd8aaf8e77555e69dd7d75171b7f3e72e052", "application/pdf"},
	{"eurlex-2011-833-el", "decision-2011-833-el.pdf", "5d3538dda4dfc7421bec5f26b7c6be48e114d1aa5ebe32971e99e5ff4a9301cf", "application/pdf"},
	{"eurlex-2011-833-pl", "decision-2011-833-pl.pdf", "18cabc9034f7052f8400ce90f96a603955af2fb0bf14bbf2b774c9c4d97cbdf0", "application/pdf"},
	{"digitally-signed-3d-portfolio", "digitally-signed-3d-portfolio.pdf", "8f8131d879037c3ed620331615606e8ba2e2e830578a1373b0648375c73f8324", "application/pdf"},
	{"old-scans-70", "old_scans-70.pdf", "f81700c42a2ea1fb76edb0ea9bece15764ad30f1956df5355aef06dc69636d26", "application/pdf"},
	{"japanese-msg", "05-japanese.msg", "9738db032a72cd0ff26e0628073cc59fde39fb5614c763916aeab996c09b556d", "application/vnd.ms-outlook"},
	{"test-pst", "testPST.pst", "f2a6b1d2cad00f574e3d1c1211c4b1c854d6526caea77213adc3da92b7813ae3", "application/vnd.ms-outlook-pst"},
	{"example-heic", "example.heic", "7f8b363e4936c0666a25f64f3a92fda10bd8e5453be4592530b65a55dd98f3f2", "image/heif"},
	{"handwriting-recognition-one", "handwriting_recognition.one", "2cff8769ccf0af6209d96d5e0650661077edba2d2bae4e4aa691f06caea35456", "application/onenote"},
	{"zip-in-zip", "zip-in-zip.zip", "09852277c75cbb5bf60f0a439f3e22a8eed78cf60b0a017af969f829e9c56aef", "application/zip"},
	{"atp-3-53", "atp-3-53.pdf", "0740e058114779ea989c3b605293f904fdb1b292949dadb1343067b1f09beaa8", "application/pdf"},
	{"leaflet-korea-1048", "leaflet-korea-1048.jpg", "41c225da1b5d4d5a2c0f1f1700e330adebab847acc679c400d8392b65647f8fa", "image/jpeg"},
	{"leaflet-iraq-iz-d002", "leaflet-iraq-iz-d002.jpg", "c5624e89a18597f1de3402d9fcec8e639e1f24714111fd75f9ab594966bcf77e", "image/jpeg"},
	{"leaflet-afghanistan-afc01aahb1000", "leaflet-afghanistan-afc01aahb1000.jpg", "e793c61385946fabd2c12caf4a0752f4591faf63505fd4ede16c793fb3faae31", "image/jpeg"},
	{"ghosts-in-the-machine", "ghosts-in-the-machine-1920x1080.mp4", "fd847081a66e4112d13f75f349e84604c575194dda7b2622ad6bd92f04f591f6", "video/mp4"},
	{"perceptions-are-reality", "perceptions-are-reality.pdf", "c7758d1bde2149d72e5ee9b60b33a62943d1614333c8bf4df33fbe0ef3bcfe25", "application/pdf"},
	{"ghost-tape-no-10", "ghost-tape-no-10.ogg", "8247643775e92d4f51b0bada3d829dda7f7a279f5610920dbcfe256e48cb75a7", "audio/ogg"},
	{"fm-5-0", "fm-5-0.pdf", "d1b5d0e660fd9373954dda356dbbd4f23dcf1d5d173755bb2c9cc95b9d76c774", "application/pdf"},
	{"atp-5-0-1", "atp-5-0-1.pdf", "686ba98f8e4b55d8855d21100135e2cafa7ca959835fe64fbd453422d97107c1", "application/pdf"},
	{"call-15-06", "call-15-06.pdf", "775ac195ae0dc5d31f9b9d2fbca6179a18bb97172436ba79025793d408cdfe2e", "application/pdf"},
	{"opord-26-03-v1", "opord-26-03-v1.docx", "16a9b5e6a3d944e38672ef895c0481668644cc1d570f4390b260d5534f6c5aea", "application/vnd.openxmlformats-officedocument.wordprocessingml.document"},
	{"opord-26-03-v2", "opord-26-03-v2.docx", "332762671109b898d329a6d2be3083ade4246d0cc7645dfb43b47c44074c90b1", "application/vnd.openxmlformats-officedocument.wordprocessingml.document"},
	{"mission-analysis-brief", "mission-analysis-brief.pptx", "0ece384c5bf8dcb2259d77f703ccf7f7333b2c258efcd1a1094bb8b2734a6392", "application/vnd.openxmlformats-officedocument.presentationml.presentation"},
	{"fm-2-0", "fm-2-0.pdf", "0d3d33a7b638bc0977256513a936da692ca01b5c6363f589d08a2f32b8a0786a", "application/pdf"},
	{"sailing-the-sea-of-osint", "sailing-the-sea-of-osint.pdf", "4e37026dc1fcd0763712ed9f29ff6329b501f8b0996fe0c9f3709bcd287c139a", "application/pdf"},
	{"tradecraft-primer", "tradecraft-primer.pdf", "48fe6cd5ef2cb9779db5bf1665386e5163b044b325eabe6be3dedfbaf422d52e", "application/pdf"},
	{"ic-osint-strategy", "ic-osint-strategy.pdf", "bfd858787b4feac54376b475ee26b7d6e0beb4fda57cb66182a8b46404f826bc", "application/pdf"},
	{"collection-plan", "collection-plan.xlsx", "1e1f4b34b062c23776a372c3d4feb36997ae720fa2e57613245192a262f8e3c5", "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"},
	{"dodm-5200-01-vol-2", "dodm-5200-01.pdf", "05c4e7d5074704194259bc81f54bb9e78dbcd28f522617bea8ec7378cdb1bbc4", "application/pdf"},
	{"adp-3-13", "adp-3-13.pdf", "dcc1dc22dde3b855bfeba575f8a8b0725345c40a90f6135d0b11a758e25bfc04", "application/pdf"},
	{"fm-3-13", "fm-3-13.pdf", "cc54e09517469b3ebc5544f66cbf4aa133c84b610667a8e350b448b5c53f1357", "application/pdf"},
	{"kuehl-ndu-io", "kuehl-ndu-io.pdf", "c3ecf337919c2e17976ac81fe359052971d66cfcb22366fb7a941b47640f7a80", "application/pdf"},
	{"bush-speech-2001-09-12", "George_W._Bush_Speech_-_September_12,_2001.ogg", "76f6a8cd7a9661ff75bcfd0c24c1f044598af8b01c2ed11455e75d4c6aebe513", "audio/ogg"},
	{"duck-and-cover-two-audio", "duck-and-cover-two-audio.mkv", "186a59042e0fe3d70ca6e391c81ca789dd0edba90058d0d9b5bdd543fabb6f72", "video/x-matroska"},
	{"tc-7-0-2", "tc-7-0-2.pdf", "84fdc0286437c7d73b385212013e2eace151940006bd4248f0112bee9892153a", "application/pdf"},
	{"ar-25-50", "ar-25-50.pdf", "870459418a92029d57611e908506552acc91a65bdf1d19f3070f6b1ce4c3e7a8", "application/pdf"},
	{"gsa-fy2027-per-diem", "gsa-fy2027-per-diem.xlsx", "818af7d0e568228804f6e8d3d475504cf0c22562544f4d808509fc4aa8790618", "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"},
}

func uploadedType(t *testing.T, path, name string) string {
	t.Helper()
	m := newMikoshi(t, 1<<30)
	if _, err := uploader(m, 0).Upload(t.Context(), path, name); err != nil {
		t.Fatal(err)
	}
	files, _ := m.completed()
	if len(files) != 1 {
		t.Fatalf("completions = %d, want 1", len(files))
	}
	return files[0].MediaType
}

func TestUploadTypesTheFixtures(t *testing.T) {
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
		{"sample.txt", "sample.md", "text/markdown"},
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
			if got := uploadedType(t, "testdata/"+c.fixture, c.name); got != c.want {
				t.Errorf("Content-Type = %q, want %q", got, c.want)
			}
		})
	}
}

func TestDatasetFilesAreEveryFileOfTheDataset(t *testing.T) {
	b, err := os.ReadFile(filepath.Join(datasetDir, "dataset.json"))
	if err != nil {
		t.Fatal(err)
	}
	var definition struct {
		Files []struct {
			ID     string `json:"id"`
			Name   string `json:"name"`
			SHA256 string `json:"sha256"`
		} `json:"files"`
	}
	if err := json.Unmarshal(b, &definition); err != nil {
		t.Fatal(err)
	}
	pinned := map[string]datasetFile{}
	for _, f := range datasetFiles {
		pinned[f.id] = f
	}
	for _, f := range definition.Files {
		p, ok := pinned[f.ID]
		switch {
		case !ok:
			t.Errorf("dataset file %s has no pinned type", f.ID)
		case p.name != f.Name:
			t.Errorf("dataset file %s is named %q, pinned as %q", f.ID, f.Name, p.name)
		case f.SHA256 != "" && p.sha256 != f.SHA256:
			t.Errorf("dataset file %s has sha256 %s, pinned as %s", f.ID, f.SHA256, p.sha256)
		}
		delete(pinned, f.ID)
	}
	for id := range pinned {
		t.Errorf("pinned file %s is not in the dataset", id)
	}
}

func TestUploadTypesEveryDatasetFile(t *testing.T) {
	cache := os.Getenv("DATASET_CACHE")
	if cache == "" {
		cache = filepath.Join(datasetDir, ".cache")
	}
	for _, f := range datasetFiles {
		t.Run(f.id, func(t *testing.T) {
			path := filepath.Join(cache, f.sha256)
			if _, err := os.Stat(path); os.IsNotExist(err) {
				t.Skipf("%s is not in the cache at %s; run `mise run dataset -- source fetch`", f.name, cache)
			}
			if got := uploadedType(t, path, f.name); got != f.want {
				t.Errorf("Content-Type = %q, want %q", got, f.want)
			}
		})
	}
}
