function __cb_write --description "Write clipboard data to a file"

    # usage: __cb_write [--newline] <file> <data> <force>
    # Parent directories are the caller's job.

    set -l newline 0
    if set -q argv[1]; and test "$argv[1]" = --newline
        set newline 1
        set -e argv[1]
    end

    set -l file $argv[1]
    set -l content $argv[2]
    set -l force $argv[3]

    if test -z "$file"
        __cb_err "no output path"
        return 1
    end

    if test -e "$file"; and test "$force" != 1
        if not __cb_confirm "$file"
            __cb_err "aborted"
            return 1
        end
    end

    if test $newline -eq 1
        printf '%s\n' "$content" > "$file"
    else
        printf '%s' "$content" > "$file"
    end

    or begin
        __cb_err "cannot write: $file"
        return 1
    end
end
