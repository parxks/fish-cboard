function __cb_plain_entities --description "Decode HTML entities to text"

    # usage: __cb_plain_entities -- <data>
    # Data is passed as an argument, not read from stdin.

    if set -q argv[1]; and test "$argv[1]" = --
        set -e argv[1]
    end
    set -l data "$argv[1]"

    # Named entities. &amp; is decoded last so that &amp;lt; turns into
    # the literal text "&lt;" instead of being decoded twice.
    set -l pairs \
        '&nbsp;' ' ' \
        '&ensp;' ' ' \
        '&emsp;' ' ' \
        '&thinsp;' ' ' \
        '&shy;' '' \
        '&lt;' '<' \
        '&gt;' '>' \
        '&quot;' '"' \
        '&apos;' "'" \
        '&mdash;' '—' \
        '&ndash;' '–' \
        '&hellip;' '…' \
        '&lsquo;' '‘' \
        '&rsquo;' '’' \
        '&ldquo;' '“' \
        '&rdquo;' '”' \
        '&bull;' '•' \
        '&middot;' '·' \
        '&copy;' '©' \
        '&reg;' '®' \
        '&trade;' '™' \
        '&euro;' '€' \
        '&pound;' '£' \
        '&yen;' '¥' \
        '&cent;' '¢' \
        '&sect;' '§' \
        '&para;' '¶' \
        '&deg;' '°' \
        '&plusmn;' '±' \
        '&times;' '×' \
        '&divide;' '÷' \
        '&frac12;' '½' \
        '&frac14;' '¼' \
        '&frac34;' '¾' \
        '&laquo;' '«' \
        '&raquo;' '»' \
        '&lsaquo;' '‹' \
        '&rsaquo;' '›' \
        '&dagger;' '†' \
        '&Dagger;' '‡' \
        '&permil;' '‰' \
        '&prime;' '′' \
        '&Prime;' '″' \
        '&larr;' '←' \
        '&rarr;' '→' \
        '&uarr;' '↑' \
        '&darr;' '↓' \
        '&harr;' '↔' \
        '&rArr;' '⇒' \
        '&le;' '≤' \
        '&ge;' '≥' \
        '&ne;' '≠' \
        '&asymp;' '≈' \
        '&infin;' '∞' \
        '&sum;' '∑' \
        '&prod;' '∏' \
        '&radic;' '√' \
        '&micro;' 'µ' \
        '&alpha;' 'α' \
        '&beta;' 'β' \
        '&gamma;' 'γ' \
        '&delta;' 'δ' \
        '&pi;' 'π' \
        '&sigma;' 'σ' \
        '&omega;' 'ω' \
        '&Omega;' 'Ω'

    while set -q pairs[1]
        set -l entity $pairs[1]
        set -l replacement $pairs[2]
        set -e pairs[1]
        set -e pairs[1]
        set data (string replace -a -- $entity $replacement $data | string collect)
    end

    # Numeric entities: &#233; and &#xE9;
    set -l seen
    set -l matches (string match -ra '&#[0-9]+;|&#[xX][0-9a-fA-F]+;' -- $data)
    for entity in $matches
        contains -- $entity $seen
        and continue
        set -a seen $entity

        set -l codepoint
        if string match -qr '^&#[xX]' -- $entity
            set -l hex (string sub -s 4 -e -1 -- $entity)
            set codepoint (math "0x$hex" 2>/dev/null)
        else
            set -l dec (string sub -s 3 -e -1 -- $entity)
            set codepoint (math $dec 2>/dev/null)
        end

        if not string match -qr '^[0-9]+$' -- "$codepoint"
            continue
        end
        if test $codepoint -le 0; or test $codepoint -gt 1114111
            continue
        end

        set -l char
        if test $codepoint -le 65535
            set char (printf '%b' "\\u"(printf '%04x' $codepoint))
        else
            set char (printf '%b' "\\U"(printf '%08x' $codepoint))
        end

        set data (string replace -a -- $entity $char $data | string collect)
    end

    set data (string replace -a -- '&amp;' '&' $data | string collect)

    printf '%s' $data
end
