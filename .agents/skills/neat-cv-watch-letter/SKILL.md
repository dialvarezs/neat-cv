---
name: neat-cv-watch-letter
description: Starts typst watch for the cover letter template template/letter.typ and opens the generated PDF with the system's default PDF viewer. Use when the cover letter template should be previewed live while editing, or to stop the running watch process.
license: MIT
compatibility: Requires the typst CLI and xdg-open (Linux).
---

# neat-cv: Live preview of the cover letter template

Starts `typst watch --root . template/letter.typ` in the background and opens
the generated PDF `template/letter.pdf` with the system's default PDF viewer.

## Usage

Run the bundled script (relative to this skill directory):

```sh
# Start (watch + open PDF)
scripts/watch.sh

# Stop
scripts/watch.sh stop
```

## Behavior

- If the watch process is already running, it will not be started twice; the PDF
  is still opened.
- The script briefly waits for the first PDF generation before launching the
  default viewer (`xdg-open` on Linux).
- Watch process log: `/tmp/typst-watch-neat-cv-letter.log`
- `stop` terminates the watch process; the open PDF window remains
  (can be closed manually).
- Note: Typst loads fonts per process. After installing fonts, restart the
  watch process via `stop` + start.
- The CV and letter watch processes are independent; each has its own skill
  (`neat-cv-watch-cv` / `neat-cv-watch-letter`) and log file.

## Notes

- The watch watches `template/letter.watch.typ`, a generated copy of `template/letter.typ`
  whose `@preview/neat-cv` import is rewritten to the local `../lib.typ` (the same
  rewrite `just compile-pdf` uses for local builds). This way the live preview
  reflects edits to both `src/` and the template files.
- The generated `template/letter.watch.typ` is a temporary build artifact: it is
  recreated on start, removed on `stop`, and gitignored (`*.watch.typ`).
- The generated `template/letter.pdf` is a build artifact; it is not tracked
  (`*.pdf` is gitignored and removed by `just clean`).
