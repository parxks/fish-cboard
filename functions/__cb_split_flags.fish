function __cb_split_flags --description "Expand bundled boolean short flags"

    # usage: __cb_split_flags <allowed-letters> <args>...
    # -pxe becomes -p -x -e when all of p, x and e are allowed.
    # Anything else is passed through unchanged, including `--`.

    set -l allowed $argv[1]
    set -e argv[1]

    if not set -q allowed[1]
        printf '%s\n' $argv
        return 0
    end

    set -l out

    for a in $argv
        # Only expand tokens made entirely of allowed letters. This keeps
        # paths, values and long options untouched.
        if string match -qr '^-[A-Za-z]{2,}$' -- $a
            set -l letters (string split '' -- (string sub -s 2 -- $a))
            set -l all_allowed 1

            for c in $letters
                if not string match -q "*$c*" -- $allowed
                    set all_allowed 0
                    break
                end
            end

            if test $all_allowed -eq 1
                for c in $letters
                    set -a out "-$c"
                end
                continue
            end
        end

        set -a out $a
    end

    if set -q out[1]
        printf '%s\n' $out
    end
end
