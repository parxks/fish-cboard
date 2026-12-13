function __cb_should_exec --description "True if the file is a script with a shebang"

    set -l file $argv[1]

    if not test -f "$file"
        return 1
    end

    head -n 1 -- "$file" 2>/dev/null | string match -q '#!*'
end
