function __cb_help --description "Colored help for cb"

    set -l topic $argv[1]

    set -l b (set_color -o blue)
    set -l c (set_color -o cyan)
    set -l g (set_color brblack)
    set -l y (set_color yellow)
    set -l n (set_color normal)

    switch "$topic"
        case copy yank
            printf "%scb copy%s - copy stdin, a file, or arguments to the clipboard\n\n" $b $n
            printf "%sUsage%s\n" $c $n
            printf "  cb copy <file>          copy file contents (binary-aware)\n"
            printf "  cb copy <text>...       join arguments with spaces and copy\n"
            printf "  ... | cb copy           copy stdin\n\n"
            printf "%sAliases%s  cbc, cby\n" $c $n
            return 0

        paste
            printf "%scb paste%s - write the clipboard to stdout or a file\n\n" $b $n
            printf "%sUsage%s\n" $c $n
            printf "  cb paste                print the clipboard (or annotate an image)\n"
            printf "  cb paste <path>         write the clipboard to path\n\n"
            printf "%sOptions%s\n" $c $n
            printf "  %s-P, --plain%s          convert Markdown/HTML/Unicode to plain text\n" $y $n
            printf "  %s    --ascii%s          transliterate accents to ASCII (with --plain)\n" $y $n
            printf "  %s    --unescape%s       decode literal \\\\n, \\\\t, \\\\uXXXX escapes\n" $y $n
            printf "  %s    --no-markdown%s    do not strip Markdown markers\n" $y $n
            printf "  %s    --no-html%s        do not convert HTML/KaTeX markup\n" $y $n
            printf "  %s-p, --mkdir%s          create parent dirs; a directory gets a generated name\n" $y $n
            printf "  %s-x, --executable%s     chmod +x the result\n" $y $n
            printf "  %s-e, --edit%s           open $EDITOR after writing\n" $y $n
            printf "  %s-f, --force%s          overwrite without prompting\n" $y $n
            printf "  %s-r, --raw%s            skip normalization (CRLF, final newline)\n" $y $n
            printf "  %s    --trim-trailing%s  strip trailing spaces and tabs per line\n" $y $n
            printf "  %s-s, --shebang%s <lang>  prepend shebang: fish, bash, python, node, ruby\n" $y $n
            printf "  %s    --annotate%s       force image annotation when no path is given\n" $y $n
            printf "  %s-h, --help%s           show this help\n\n" $y $n
            printf "%sShort flags bundle%s: %scbp -pxe file.sh%s = -p -x -e\n\n" $c $n $g $n
            printf "%sExamples%s\n" $c $n
            printf "  cb paste script.fish                   write next to cwd\n"
            printf "  cb paste -pxe bin/run.sh                mkdir, chmod, edit\n"
            printf "  cb paste -p src/                        create dir, name by shebang\n"
            printf "  cb paste -s fish -x tools/sync.fish     shebang + executable\n"
            printf "  cb paste -P notes.md                    strip Markdown/HTML artifacts\n\n"
            printf "%sAliases%s  cbp\n" $c $n
            return 0

        clean
            printf "%scb clean%s - convert text to plain English\n\n" $b $n
            printf "%sUsage%s\n" $c $n
            printf "  cb clean [file...]       clean files, or stdin/clipboard when omitted\n\n"
            printf "%sOptions%s\n" $c $n
            printf "  %s-i, --in-place%s       rewrite files in place\n" $y $n
            printf "  %s    --check%s          list files that would change (exit 1 if any)\n" $y $n
            printf "  %s    --ascii%s          transliterate accents to ASCII\n" $y $n
            printf "  %s    --unescape%s       decode literal escape sequences\n" $y $n
            printf "  %s    --no-markdown%s    keep Markdown markers\n" $y $n
            printf "  %s    --no-html%s        keep HTML tags\n" $y $n
            printf "  %s-h, --help%s           show this help\n\n" $y $n
            printf "%sExamples%s\n" $c $n
            printf "  cat page.html | cb clean\n"
            printf "  cb clean --check notes.md\n"
            printf "  cb clean -i README.md\n\n"
            return 0

        wd cwd path
            printf "%scb wd%s - copy a realpath to the clipboard\n\n" $b $n
            printf "%sUsage%s\n" $c $n
            printf "  cb wd                  copy the current directory (realpath)\n"
            printf "  cb wd <path>           copy the realpath of path\n\n"
            printf "%sAliases%s  cbwd (cwd and path still accepted)\n" $c $n
            return 0

        "*"
            printf "%sfish-cboard%s - clipboard workflow for fish\n\n" $b $n
            printf "%sUsage%s\n" $c $n
            printf "  cb <command> [options] [args]\n"
            printf "  cb -h | --help | help <command>\n\n"
            printf "%sCommands%s\n" $c $n
            printf "  %scopy%s, %syank%s      copy stdin, a file, or arguments\n" $y $n $y $n
            printf "  %spaste%s             write the clipboard to a file (or stdout)\n" $y $n
            printf "  %sclean%s             convert Markdown/HTML/Unicode to plain text\n" $y $n
            printf "  %swd%s                copy a realpath (cwd / path aliases)\n\n" $y $n
            printf "%sAliases%s\n" $c $n
            printf "  cbc - cb copy   cby - cb yank   cbp - cb paste   cbwd - cb wd\n\n"
            printf "%sExamples%s\n" $c $n
            printf "  cat notes.txt | cbc                     copy a file from stdin\n"
            printf "  cby 'quick note'                       copy arguments\n"
            printf "  cbp -pxe bin/run.sh                     paste, mkdir, chmod, edit\n"
            printf "  cbp -s fish tools/sync.fish             prepend a shebang\n"
            printf "  cbp -P notes.md                         paste as plain text\n"
            printf "  cat page.html | cb clean                strip HTML/Markdown artifacts\n"
            printf "  cbwd src/                               copy realpath of src\n\n"
            printf "%sRun %scb help <command>%s for command-specific help.%s\n" $g $n $g $n $n
            return 0
    end
end
