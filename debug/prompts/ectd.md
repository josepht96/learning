Prompt:

Write a single self-contained Python 3 script, gen_corpus.py, that generates a synthetic test corpus plus an SQS message file for load-testing a document-parsing service. Use only pip-installable libraries (reportlab, python-docx, openpyxl, python-pptx). Don't call any external service.

Files go under /tmp/corpus/<appType>/<appNum>/<seq>/m<module>/. Create about 600 files across 30 fake submissions (appNum is a 6-digit number, seq is 0000 to 0010).

┌───────┬───────────────┬───────────────────────────────────────────────────────────┐
│ Share │     Type      │                           Size                            │
├───────┼───────────────┼───────────────────────────────────────────────────────────┤
│ 40%   │ PDF           │ 1–200 pages of lorem-style text, with a few at 300+ pages │
├───────┼───────────────┼───────────────────────────────────────────────────────────┤
│ 25%   │ DOCX          │ with tables and headings                                  │
├───────┼───────────────┼───────────────────────────────────────────────────────────┤
│ 15%   │ XLSX          │ multiple sheets, 1k–50k rows                              │
├───────┼───────────────┼───────────────────────────────────────────────────────────┤
│ 10%   │ PPTX          │                                                           │
├───────┼───────────────┼───────────────────────────────────────────────────────────┤
│ 10%   │ .txt and .xml │                                                           │
└───────┴───────────────┴───────────────────────────────────────────────────────────┘

Make 3 files about 40–48MB. Make 1 file just over 50MB.

Bad files (about 15 in total, named with a BAD_ prefix):
- A truncated PDF.
- A zero-byte PDF.
- A PDF that is random bytes.
- A DOCX that is a corrupt zip.
- A zip-bomb-style DOCX or XLSX that is small on disk but expands very large. Cap the expanded size at about 2GB.
- An XML file nested 5,000 levels deep.

Messages: write /tmp/corpus/messages.jsonl, one JSON object per file, shuffled, with exactly these fields:

{"documentId":"<uuid>","appType":"BLA","appNum":"123456","sequenceNumber":"0001","coreid":"<uuid>","moduleName":"m3","fileName":"<name WITHOUT extension>","filePath":"tmp/corpus/BLA/123456/0001/m3/<name>.pdf","fileExtension":"pdf","title":"<name>","fileSize":"<bytes as string>"}

filePath must have no leading slash and must be relative to /, because the service prepends /. Use \ nowhere.

Also output:
- /tmp/corpus/manifest.csv with columns path, type, bytes, expected_pages, is_bad. expected_pages should be exact for PDFs and PPTX, and blank otherwise.
- A summary printed at the end: file counts by type, total size, and bad-file count.

Requirements:
- Use a fixed random seed.
- Stream or chunk the large files so memory stays under 2GB.
- Take a --scale flag (default 1.0) that multiplies the file counts, and a --out flag for the root directory.
- Add short comments, and keep the script under about 300 lines.