function __cb_plain_markdown --description "Convert Markdown syntax to plain text"

    # usage: __cb_plain_markdown -- <data>
    # Formatting markers are removed, but the actual text and code are kept.
    # Emphasis rules use boundaries so snake_case and __dunder__ names are
    # not mangled.

    if set -q argv[1]; and test "$argv[1]" = --
        set -e argv[1]
    end
    set -l data "$argv[1]"

    # Fenced code blocks: drop the fence lines, keep the code.
    set data (string replace -ra '(?m)^[ \t]{0,3}(`{3,}|~{3,})[^\n]*$' '' -- $data | string collect)

    # Headings, blockquotes, and horizontal rules.
    set data (string replace -ra '(?m)^[ \t]{0,3}#{1,6}[ \t]+' '' -- $data | string collect)
    set data (string replace -ra '(?m)^[ \t]{0,3}(=+|-+)[ \t]*$' '' -- $data | string collect)
    set data (string replace -ra '(?m)^[ \t]{0,3}>[ \t]?' '' -- $data | string collect)
    set data (string replace -ra '(?m)^[ \t]{0,3}((\*[ \t]*){3,}|(-[ \t]*){3,}|(_[ \t]*){3,})$' '' -- $data | string collect)

    # Task list checkboxes become ordinary list items.
    set data (string replace -ra '(?m)^([ \t]*[-*+][ \t]+)\[[ xX]\][ \t]+' '$1' -- $data | string collect)

    # Links and images. The URL is preserved in parentheses by default.
    set data (string replace -ra '!?\[([^\]]*)\]\(([^)\s]+)(?:[ \t]+["\x27][^"\x27]*["\x27])?\)' '$1 ($2)' -- $data | string collect)
    set data (string replace -ra '!?\[([^\]]*)\]\[[^\]]*\]' '$1' -- $data | string collect)
    set data (string replace -ra '(?m)^[ \t]{0,3}\[[^\]]+\]:[ \t]*\S+.*$' '' -- $data | string collect)
    set data (string replace -ra '\[\^[^\]]+\]' '' -- $data | string collect)

    # Inline code and emphasis.
    set data (string replace -ra '(`+)(.+?)\1' '$2' -- $data | string collect)
    set data (string replace -ra '\*\*(?=\S)(.+?)(?<=\S)\*\*' '$1' -- $data | string collect)
    # Require a non-identifier character inside __...__ so Python-style
    # dunders such as __init__ survive.
    set data (string replace -ra '(?<!\w)__(?=\S)(?=[^_]*[^A-Za-z0-9_])(.+?)(?<=\S)__(?!\w)' '$1' -- $data | string collect)
    set data (string replace -ra '(?<![\w*])\*(?=\S)(.+?)(?<=\S)\*(?![\w*])' '$1' -- $data | string collect)
    set data (string replace -ra '(?<![\w_])_(?=\S)(?=[^_])(.+?)(?<=[^_])_(?![\w_])' '$1' -- $data | string collect)
    set data (string replace -ra '~~(?=\S)(.+?)(?<=\S)~~' '$1' -- $data | string collect)

    # Tables: drop separator rows and unwrap cell pipes.
    set data (string replace -ra '(?m)^[ \t]*\|?[ \t:|-]+\|?[ \t]*$' '' -- $data | string collect)
    set data (string replace -ra '(?m)^[ \t]*\|(.*)\|[ \t]*$' '$1' -- $data | string collect)
    set data (string replace -ra '[ \t]*\|[ \t]*' ' | ' -- $data | string collect)

    # Backslash escapes for Markdown punctuation.
    set data (string replace -ra '\\\\([\\`*_{}\[\]()#+\-.!|>~])' '$1' -- $data | string collect)

    printf '%s' $data
end
