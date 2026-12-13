function __cb_plain_html --description "Convert HTML/KaTeX clipboard markup to text"

    # usage: __cb_plain_html -- <data>
    # This is a deliberately small HTML-to-text converter. It does not try
    # to be a browser: it removes non-content elements, keeps readable text
    # and link targets, and leaves the final whitespace pass to __cb_plain.

    if set -q argv[1]; and test "$argv[1]" = --
        set -e argv[1]
    end
    set -l data "$argv[1]"
    set -l nl (printf '\n' | string collect -N)

    # Comments and non-content elements.
    set data (string replace -ra '(?s)<!--.*?-->' '' -- $data | string collect)
    set data (string replace -ra '(?is)<(script|style|head|noscript|svg|template)\b[^>]*>.*?</\1\s*>' '' -- $data | string collect)

    # KaTeX/MathML carries a machine-readable copy of the same formula
    # next to the visible HTML. Remove the MathML copy to avoid duplicate
    # words in the output.
    set data (string replace -ra '(?is)<math\b[^>]*>.*?</math\s*>' '' -- $data | string collect)

    # Links become "text (url)"; image alt text is kept.
    set data (string replace -ra '(?is)<a\b[^>]*\bhref\s*=\s*["\x27]([^"\x27]+)["\x27][^>]*>(.*?)</a\s*>' '$2 ($1)' -- $data | string collect)
    set data (string replace -ra '(?is)<img\b[^>]*\balt\s*=\s*["\x27]([^"\x27]*)["\x27][^>]*>' '$1' -- $data | string collect)
    set data (string replace -ra '(?is)<img\b[^>]*>' '' -- $data | string collect)

    # Block-level boundaries become newlines; list items get a marker.
    set data (string replace -ra '(?i)<br\s*/?>' $nl -- $data | string collect)
    set data (string replace -ra '(?i)<li\b[^>]*>' "$nl- " -- $data | string collect)
    set data (string replace -ra '(?i)</?(p|div|section|article|header|footer|main|aside|nav|blockquote|pre|ul|ol|table|tr|h[1-6])\b[^>]*>' $nl -- $data | string collect)
    set data (string replace -ra '(?i)</t[dh]\s*>' ' | ' -- $data | string collect)

    # Any remaining tag is inline formatting.
    set data (string replace -ra '(?s)<[^>]+>' '' -- $data | string collect)

    # Decode entities after tags so &lt;script&gt; stays literal text.
    set data (__cb_plain_entities -- $data | string collect)

    printf '%s' $data
end
