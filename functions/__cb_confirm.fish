function __cb_confirm
    set -l file $argv[1]

    # Read from the terminal so a piped copy/paste command cannot consume
    # the prompt's answer.
    set -l answer
    if test -r /dev/tty
        read -P "$file exists. overwrite? [y/N] " answer < /dev/tty
    else
        __cb_err "$file exists (use --force in non-interactive mode)"
        return 1
    end

    switch $answer
        case y Y yes YES
            return 0
        case '*'
            return 1
    end
end
