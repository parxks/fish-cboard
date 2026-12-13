function __cb_normalize --description "Normalize text passed as an argument"

    # usage: __cb_normalize [--trim-trailing] -- <data>
    # Data is passed as an argument on purpose: Fish does not give a
    # command substitution inside a function the stdin of an in-process
    # pipeline, so reading it with `cat` silently produced empty output.

    set -l trim 0
    if set -q argv[1]; and test "$argv[1]" = --trim-trailing
        set trim 1
        set -e argv[1]
    end
    if set -q argv[1]; and test "$argv[1]" = --
        set -e argv[1]
    end

    set -l data "$argv[1]"

    # Accept CRLF and bare CR input.
    set data (string replace -a \r '' -- $data | string collect)

    if test $trim -eq 1
        set data (string replace -ra '(?m)[[:blank:]]+$' '' -- $data | string collect)
    end

    # Strip trailing newlines. Callers decide whether the result needs a
    # final newline: files normally do, stdout usually does not.
    set data (string replace -ra '\n+$' '' -- $data | string collect)

    printf '%s' $data
end
