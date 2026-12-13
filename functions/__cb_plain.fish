function __cb_plain --description "Convert Markdown/HTML/Unicode clipboard artifacts to plain text"

    # usage: __cb_plain [--ascii] [--unescape] [--no-markdown] [--no-html] -- <data>
    # Data is passed as an argument, not read from stdin.

    if set -q argv[1]; and test "$argv[1]" = --
        set -e argv[1]
    end

    argparse -n __cb_plain "ascii" "unescape" "no-markdown" "no-html" -- $argv
    or return 1

    set -l data "$argv[1]"
    if not set -q argv[1]
        return 0
    end

    set -l nl (printf '\n' | string collect -N)

    # Repair the most common double-encoded UTF-8 when iconv is available.
    set data (__cb_fix_mojibake -- $data | string collect)

    # Raw HTML requires HTML-aware handling. Markdown-only text does not.
    if not set -q _flag_no_html
        if string match -qr '(?i)<(?:!doctype|html|body|head|div|span|p|br|hr|a|img|b|i|u|s|small|mark|sub|sup|table|thead|tbody|tfoot|tr|t[dh]|math|h[1-6]|li|ul|ol|dl|dt|dd|pre|code|kbd|samp|var|em|strong|del|ins|blockquote|figure|figcaption|script|style)\b' -- $data
            set data (__cb_plain_html -- $data | string collect)
        end
    end

    # Decode any entities left in plain text or Markdown.
    set data (__cb_plain_entities -- $data | string collect)

    if not set -q _flag_no_markdown
        set data (__cb_plain_markdown -- $data | string collect)
    end

    set data (__cb_plain_unicode -- $data | string collect)

    if set -q _flag_ascii
        set data (__cb_plain_ascii -- $data | string collect)
    end

    if set -q _flag_unescape
        set data (__cb_plain_unescape -- $data | string collect)
    end

    # Whitespace cleanup. Do not collapse ordinary runs of spaces: code and
    # aligned text should survive.
    set data (string replace -a \r '' -- $data | string collect)
    set data (string replace -ra '(?m)[ \t]+$' '' -- $data | string collect)
    set data (string replace -ra '\n{3,}' "$nl$nl" -- $data | string collect)
    set data (string replace -ra '\A\n+|\n+\z' '' -- $data | string collect)

    printf '%s' $data
end

function __cb_fix_mojibake --description "Repair double-encoded UTF-8 when it is safe"
    if set -q argv[1]; and test "$argv[1]" = --
        set -e argv[1]
    end
    set -l data "$argv[1]"

    if not type -q iconv
        printf '%s' $data
        return 0
    end

    # The usual visual signature of Latin-1/UTF-8 mojibake.
    if not string match -qr '[ÃÂâð]' -- $data
        printf '%s' $data
        return 0
    end

    set -l fixed (printf '%s' $data | iconv -f UTF-8 -t ISO-8859-1 2>/dev/null | string collect)
    set -l st $pipestatus[2]
    if test $st -ne 0; or not set -q fixed[1]
        printf '%s' $data
        return 0
    end

    # Only accept the repair when the result is valid UTF-8. This prevents
    # normal accented text from being damaged.
    if printf '%s' $fixed | iconv -f UTF-8 -t UTF-8 >/dev/null 2>&1
        printf '%s' $fixed
    else
        printf '%s' $data
    end
end

function __cb_plain_unescape --description "Decode common literal escape sequences"
    if set -q argv[1]; and test "$argv[1]" = --
        set -e argv[1]
    end
    set -l data "$argv[1]"
    set -l nl (printf '\n' | string collect -N)
    set -l tab (printf '\t' | string collect -N)

    set data (string replace -a -- '\\n' $nl $data | string collect)
    set data (string replace -a -- '\\t' $tab $data | string collect)
    set data (string replace -a -- '\\r' '' $data | string collect)
    set data (string replace -a -- '\\"' '"' $data | string collect)
    set data (string replace -a -- "\\\\" "\\" $data | string collect)

    printf '%s' $data
end
