#!/usr/bin/env fish
# fish-cboard test suite. Run with: fish tests/run.fish

set -g root (realpath (dirname (status filename))/..)
set -g tmp (mktemp -d)
set -g failures 0
set -g tests 0

function cleanup --on-process-exit
    rm -rf -- $tmp
end

# No real clipboard backend during tests.
set -e WAYLAND_DISPLAY
set -e DISPLAY

function fish_clipboard_paste
    if test -f $tmp/clip
        cat $tmp/clip
    else
        return 1
    end
end

function fish_clipboard_copy
    cat > $tmp/clip
end

for f in $root/functions/*.fish
    source $f
end

function check
    set -l desc $argv[1]
    set -l expected $argv[2]
    set -l actual $argv[3]
    set -g tests (math $tests + 1)
    if test "$expected" = "$actual"
        echo "ok - $desc"
    else
        set -g failures (math $failures + 1)
        echo "not ok - $desc"
        echo "  expected: "(string escape -- $expected)
        echo "  actual:   "(string escape -- $actual)
    end
end

function check_last
    check "$argv[1]" "$argv[2]" "$__actual"
end

function check_status
    set -l desc $argv[1]
    set -l expected $argv[2]
    set -l actual $argv[3]
    set -g tests (math $tests + 1)
    if test "$expected" = "$actual"
        echo "ok - $desc"
    else
        set -g failures (math $failures + 1)
        echo "not ok - $desc (expected status $expected, got $actual)"
    end
end

function set_clip
    printf '%s' $argv[1] > $tmp/clip
end

function read_clip
    read -zg __actual < $tmp/clip
end

function read_file
    read -zg __actual < $argv[1]
end

function capture
    $argv | read -zg __actual
end

function trim_actual
    set -g __actual (string replace -ra '\n+$' '' -- $__actual | string collect)
end

# --- syntax ---------------------------------------------------------------
for f in $root/functions/*.fish $root/completions/*.fish $root/conf.d/*.fish
    fish -n $f
    check_status "parse "(path basename $f) 0 $status
end

# --- copy -----------------------------------------------------------------
set_clip ''
cb copy alpha beta
read_clip
check_last "copy joins arguments" 'alpha beta'

printf 'file\ncontents\n' > $tmp/input.txt
set_clip ''
cb copy $tmp/input.txt
read_clip
check_last "copy reads a file" "file
contents
"

set_clip ''
printf 'from\nstdin\n' | cb copy
read_clip
check_last "copy reads stdin" "from
stdin
"

# --- paste ----------------------------------------------------------------
set_clip "hello
world
"
capture cb paste
trim_actual
check_last "paste prints to stdout" "hello
world"

set_clip "hello
"
cb paste -f $tmp/out.txt
check_status "paste writes a file" 0 $status
read_file $tmp/out.txt
check_last "paste file content" "hello
"

set_clip "flags
"
cb paste $tmp/flags.txt -f
check_status "flags after the path" 0 $status
read_file $tmp/flags.txt
check_last "flags after the path output" "flags
"

set_clip "bundle
"
cb paste -p $tmp/dir/
check_status "bundled -p with directory" 0 $status
read_file $tmp/dir/clipboard.txt
check_last "bundled -p output" "bundle
"

printf 'crlf\r\nline\r\n' > $tmp/clip
cb paste -f $tmp/crlf.txt
read_file $tmp/crlf.txt
check_last "CRLF is normalized" "crlf
line
"

cb paste -r -f $tmp/raw.txt
read_file $tmp/raw.txt
set -g __expected (printf 'crlf\r\nline\r\n' | string collect -N)
check_last "raw preserves CRLF" "$__expected"

set_clip "trail   
"
cb paste --trim-trailing -f $tmp/trim.txt
read_file $tmp/trim.txt
check_last "trim trailing whitespace" "trail
"

set_clip "#!/usr/bin/env fish
echo hi
"
cb paste -x -f $tmp/script.fish
test -x $tmp/script.fish
check_status "paste -x makes executable" 0 $status

# --- plain text -----------------------------------------------------------
set_clip '## Title

**bold** and `code` and [link](https://example.com)
snake_case __init__
'
capture cb paste -P
trim_actual
check_last "plain markdown" 'Title

bold and code and link (https://example.com)
snake_case __init__'

set_clip '<h1>Title &amp; More</h1><p>Hello <b>world</b>.</p><ul><li>One</li><li>Two</li></ul><p>See <a href="https://example.com">docs</a>.</p>'
capture cb paste -P
trim_actual
check_last "plain html" 'Title & More

Hello world.

- One
- Two

See docs (https://example.com).'

set_clip 'a <b>bold</b> &amp; <i>italic</i>'
capture cb paste -P
trim_actual
check_last "plain inline html" 'a bold & italic'

set_clip 'x &#233; &#x1F600; &mdash; done&hellip;'
capture cb paste -P
trim_actual
check_last "plain entities" 'x é 😀 - done...'

set_clip 'smart “quotes” — done… nbsp here zero​width'
capture cb paste -P
trim_actual
check_last "plain unicode" 'smart "quotes" - done... nbsp here zerowidth'

# Double-encoded UTF-8: café “quote” — dash
set_clip (printf 'caf\303\203\302\251 \303\242\302\200\302\234quote\303\242\302\200\302\235 \303\242\302\200\302\224 dash')
capture cb paste -P
trim_actual
check_last "plain mojibake" 'café "quote" - dash'

# --- clean ----------------------------------------------------------------
set -l htmlfile $tmp/page.html
printf '<p>Hello <b>world</b> &amp; friends</p>\n' > $htmlfile
capture cb clean $htmlfile
trim_actual
check_last "clean file to stdout" 'Hello world & friends'

cp $htmlfile $tmp/inplace.html
cb clean -i $tmp/inplace.html
read_file $tmp/inplace.html
set -g __expected (printf 'Hello world & friends\n' | string collect -N)
check_last "clean in place" "$__expected"

cb clean --check $tmp/inplace.html
check_status "clean --check is quiet when clean" 0 $status

capture cb clean $tmp/inplace.html
trim_actual
check_last "clean prints unchanged content" 'Hello world & friends'

printf '<b>stdin</b> &amp; more\n' | cb clean > $tmp/clean-stdin.txt
read_file $tmp/clean-stdin.txt
trim_actual
check_last "clean reads stdin" 'stdin & more'

printf '<b>dirty</b>\n' > $tmp/dirty.html
cb clean --check $tmp/dirty.html > $tmp/check-report.txt
check_status "clean --check reports dirty files" 1 $status
read_file $tmp/check-report.txt
trim_actual
check_last "clean --check prints the dirty path" $tmp/dirty.html

# --- automatic HTML fallback ----------------------------------------------
# Simulate a browser clipboard that only offers text/html.
function __cb_clipboard_read_text
    return 1
end
function __cb_clipboard_read_type
    printf '<p>Only <b>HTML</b> &amp; <a href="https://x.test">link</a></p>'
end
function __cb_clipboard_has_type
    test "$argv[1]" = text/html
end
capture cb paste
trim_actual
check_last "paste falls back to HTML" 'Only HTML & link (https://x.test)'

# --- wd -------------------------------------------------------------------
cd $tmp
cbwd .
read_clip
trim_actual
check_last "cbwd forwards arguments" (realpath $tmp)

# --- summary --------------------------------------------------------------
echo
if test $failures -eq 0
    echo "$tests tests passed"
    exit 0
else
    echo "$failures of $tests tests failed"
    exit 1
end
