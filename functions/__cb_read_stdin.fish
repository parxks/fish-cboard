function __cb_read_stdin --description "Read all of stdin into __cb_stdin_data"

    # `read` called directly inside a `switch` block does not inherit the
    # caller's stdin in Fish, and command substitutions inside a function
    # running on the right side of a pipeline lose it too. Calling this
    # helper as a plain command works, so it stores the result globally.
    set -l data
    read -zf data
    or begin
        set -e -g __cb_stdin_data
        return 1
    end
    set -g __cb_stdin_data "$data"
end
