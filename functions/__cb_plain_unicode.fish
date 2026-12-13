function __cb_plain_unicode --description "Replace common Unicode and terminal artifacts with plain text"

    # usage: __cb_plain_unicode [--ascii] -- <data>
    # Data is passed as an argument, not read from stdin.

    set -l ascii 0
    if set -q argv[1]; and test "$argv[1]" = --ascii
        set ascii 1
        set -e argv[1]
    end
    if set -q argv[1]; and test "$argv[1]" = --
        set -e argv[1]
    end
    set -l data "$argv[1]"
    set -l nl (printf '\n' | string collect -N)

    # Terminal escape sequences.
    set data (string replace -ra '\x1b\][^\x07]*\x07' '' -- $data | string collect)
    set data (string replace -ra '\x1b\[[0-9;?]*[ -/]*[@-~]' '' -- $data | string collect)

    # Invisible formatting characters: soft hyphen, zero-width space,
    # word joiner, BOM and bidi controls.
    set data (string replace -ra '[\x{00ad}\x{200b}\x{2060}\x{feff}\x{202a}-\x{202e}\x{2066}-\x{2069}]' '' -- $data | string collect)

    # Unicode spaces become ordinary spaces.
    set data (string replace -ra '[\x{00a0}\x{2007}\x{202f}\x{3000}]' ' ' -- $data | string collect)
    set data (string replace -a -- (printf '\u2028') $nl $data | string collect)
    set data (string replace -a -- (printf '\u2029') $nl $data | string collect)

    # Quotes and apostrophes.
    set data (string replace -ra '[\x{2018}\x{2019}\x{201a}\x{201b}\x{2032}]' "'" -- $data | string collect)
    set data (string replace -ra '[\x{201c}\x{201d}\x{201e}\x{201f}\x{2033}]' '"' -- $data | string collect)
    set data (string replace -ra '[\x{00ab}\x{00bb}]' '"' -- $data | string collect)
    set data (string replace -ra '[\x{2039}\x{203a}]' "'" -- $data | string collect)

    # Dashes and ellipsis.
    set data (string replace -ra '[\x{2010}-\x{2015}\x{2212}]' '-' -- $data | string collect)
    set data (string replace -a -- '…' '...' $data | string collect)
    set data (string replace -ra '[\x{2022}\x{25cf}\x{25aa}]' '-' -- $data | string collect)

    # Common symbols and operators.
    set data (string replace -ra '[\x{00d7}\x{2715}\x{2716}]' 'x' -- $data | string collect)
    set data (string replace -ra '[\x{00f7}]' '/' -- $data | string collect)
    set data (string replace -a -- '≤' '<=' $data | string collect)
    set data (string replace -a -- '≥' '>=' $data | string collect)
    set data (string replace -a -- '≠' '!=' $data | string collect)
    set data (string replace -a -- '≈' '~=' $data | string collect)
    set data (string replace -a -- '→' '->' $data | string collect)
    set data (string replace -a -- '←' '<-' $data | string collect)
    set data (string replace -a -- '↔' '<->' $data | string collect)
    set data (string replace -a -- '⇒' '=>' $data | string collect)

    # Ligatures.
    set data (string replace -a -- 'ﬀ' 'ff' $data | string collect)
    set data (string replace -a -- 'ﬁ' 'fi' $data | string collect)
    set data (string replace -a -- 'ﬂ' 'fl' $data | string collect)
    set data (string replace -a -- 'ﬃ' 'ffi' $data | string collect)
    set data (string replace -a -- 'ﬄ' 'ffl' $data | string collect)

    # Typographic symbols that are often unwanted in plain text.
    set data (string replace -a -- '©' '(c)' $data | string collect)
    set data (string replace -a -- '®' '(r)' $data | string collect)
    set data (string replace -a -- '™' '(tm)' $data | string collect)

    if test $ascii -eq 1
        set data (__cb_plain_ascii -- $data | string collect)
    end

    printf '%s' $data
end

function __cb_plain_ascii --description "Best-effort ASCII transliteration"
    if set -q argv[1]; and test "$argv[1]" = --
        set -e argv[1]
    end
    set -l data "$argv[1]"

    # A small built-in map keeps this useful without external tools.
    set -l pairs \
        'à' 'a' 'á' 'a' 'â' 'a' 'ã' 'a' 'ä' 'a' 'å' 'a' \
        'À' 'A' 'Á' 'A' 'Â' 'A' 'Ã' 'A' 'Ä' 'A' 'Å' 'A' \
        'ç' 'c' 'Ç' 'C' \
        'è' 'e' 'é' 'e' 'ê' 'e' 'ë' 'e' \
        'È' 'E' 'É' 'E' 'Ê' 'E' 'Ë' 'E' \
        'ì' 'i' 'í' 'i' 'î' 'i' 'ï' 'i' \
        'Ì' 'I' 'Í' 'I' 'Î' 'I' 'Ï' 'I' \
        'ñ' 'n' 'Ñ' 'N' \
        'ò' 'o' 'ó' 'o' 'ô' 'o' 'õ' 'o' 'ö' 'o' 'ø' 'o' \
        'Ò' 'O' 'Ó' 'O' 'Ô' 'O' 'Õ' 'O' 'Ö' 'O' 'Ø' 'O' \
        'ù' 'u' 'ú' 'u' 'û' 'u' 'ü' 'u' \
        'Ù' 'U' 'Ú' 'U' 'Û' 'U' 'Ü' 'U' \
        'ý' 'y' 'ÿ' 'y' 'Ý' 'Y' \
        'ß' 'ss' 'æ' 'ae' 'Æ' 'AE' 'œ' 'oe' 'Œ' 'OE'

    while set -q pairs[1]
        set -l from $pairs[1]
        set -l to $pairs[2]
        set -e pairs[1]
        set -e pairs[1]
        set data (string replace -a -- $from $to $data | string collect)
    end

    printf '%s' $data
end
