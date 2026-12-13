# fish-cboard

A small Fish clipboard workflow utility built on top of Fish's
`fish_clipboard_copy` and `fish_clipboard_paste`.

Requires:

- Fish >= 3.6
- `fish_clipboard_copy` and `fish_clipboard_paste`
- Optional: `wl-clipboard`/`xclip` for MIME-aware and binary clipboard data
- Optional: `iconv` for automatic mojibake repair

## Commands

### Copy

    cb copy file.txt
    cat file.txt | cb copy
    cb copy "some text"

Binary files are copied with their MIME type when the backend supports it.

### Paste

Print to stdout:

    cb paste

Write to a file:

    cb paste script.fish

Paste and convert rich clipboard data to plain text:

    cb paste -P notes.md

### Clean

Convert Markdown, HTML/KaTeX, HTML entities, smart quotes, dashes and
other Unicode artifacts to plain text without touching the clipboard:

    cat page.html | cb clean
    cb clean --check notes.md
    cb clean -i README.md

`cb clean` reads stdin when it is piped or redirected, otherwise the
clipboard. `--check` prints files that would change and exits with status 1.

If a browser clipboard only offers HTML, `cb paste` automatically converts
that HTML to text instead of failing.

## Options

### Plain text conversion

`-P`, `--plain` enables conversion for `cb paste`:

- Markdown headings, emphasis, links, code fences and tables
- HTML tags, links, images and KaTeX/MathML duplication
- HTML entities (`&amp;`, `&#233;`, `&mdash;`, ...)
- smart quotes, dashes, ellipses, NBSP and zero-width characters
- common double-encoded UTF-8 (mojibake)

Additional flags:

    --ascii          transliterate accents to ASCII
    --unescape       decode literal \n, \t, \uXXXX escapes
    --no-markdown    keep Markdown markers
    --no-html        keep HTML tags

### Executable

    cb paste -x script.sh

### Shebang

    cb paste -s fish script.fish

Supported languages: `fish`, `bash`/`sh`, `python`/`py`, `node`/`js`,
`ruby`/`rb`.

### Editor

    cb paste -e script.fish

### Force overwrite

    cb paste -f file

### Directory creation

    cb paste -p src/
    cb paste -p build/script.sh

A trailing slash or an existing directory gets a generated filename.

### Raw mode

    cb paste -r file

`--raw` preserves the clipboard text exactly (CRLF and final newline
included). By default paste normalizes CRLF to LF and adds one final
newline for files.

### Trim trailing whitespace

    cb paste --trim-trailing file

## Short aliases

    cby       -> cb yank
    cbp       -> cb paste
    cbc       -> cb copy
    cbcwd     -> cb cwd
    cbpath    -> cb path

Bundled short flags work too:

    cbp -pxe bin/run.sh      # -p -x -e

## Examples

Create an executable Fish script:

    cby -s fish -x install.fish

Copy the current directory:

    cbcwd

Copy an absolute path:

    cbpath ./file.txt

Paste a browser selection as clean text:

    cb paste -P notes.txt

Clean a downloaded HTML page:

    cb clean --check page.html
    cb clean -i page.html

## Development

No build step. Functions are loaded from `functions/` and config from
`conf.d/`.

Run the test suite:

    fish tests/run.fish
