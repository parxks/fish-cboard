function cb --description "fish-cboard clipboard utility"

    if test (count $argv) -eq 0
        __cb_help
        return 1
    end

    set -l cmd $argv[1]
    set -e argv[1]

    if contains -- $cmd -h --help help
        __cb_help $argv[1]
        return 0
    end

    switch $cmd

        case copy yank
            argparse -n "cb copy" "h/help" -- $argv
            or return 1

            if set -q _flag_help
                __cb_help copy
                return 0
            end

            if test (count $argv) -eq 0
                if isatty stdin
                    __cb_err "cb copy: nothing to copy (pass a file, arguments, or pipe stdin)"
                    return 1
                end

                __cb_read_stdin
                set -l data "$__cb_stdin_data"
                set -e -g __cb_stdin_data
                if not set -q data[1]; or test -z "$data"
                    __cb_err "cb copy: empty input"
                    return 1
                end
                printf '%s' $data | __cb_clipboard_copy_text
                return $status
            end

            if test (count $argv) -eq 1; and test -f "$argv[1]"
                __cb_clipboard_copy_file $argv[1]
                return $status
            end

            set -l data (string join " " -- $argv)
            printf '%s' $data | __cb_clipboard_copy_text
            return $status

        case paste
            set -l argv (__cb_split_flags pxefrh $argv)

            argparse -n "cb paste" \
                "x/executable" \
                "f/force" \
                "e/edit" \
                "r/raw" \
                "p/mkdir" \
                "h/help" \
                "P/plain" \
                "trim-trailing" \
                "s/shebang=" \
                "ascii" \
                "unescape" \
                "no-markdown" \
                "no-html" \
                "annotate" \
                -- $argv
            or return 1

            if set -q _flag_help
                __cb_help paste
                return 0
            end

            if test (count $argv) -gt 1
                __cb_err "cb paste: expected at most one path argument"
                return 1
            end

            set -l target
            if set -q argv[1]
                set target $argv[1]
            end

            # No target: print to stdout (or annotate an image interactively).
            if test -z "$target"
                set -l want_annotate 0
                if set -q _flag_annotate
                    set want_annotate 1
                else if isatty stdout
                    set -l bin (__cb_clipboard_binary_type 2>/dev/null)
                    if test -n "$bin"; and string match -qr '^image/' -- $bin; and not __cb_clipboard_has_text
                        set want_annotate 1
                    end
                end

                if test $want_annotate -eq 1
                    __cb_annotate
                    switch $status
                        case 0
                            return 0
                        case 3
                            # Not an image after all; fall through to text.
                        case "*"
                            return 1
                    end
                end

                set -l data (__cb_clipboard_read_text | string collect -N)
                set -l st $pipestatus[1]

                if test $st -ne 0; or not set -q data[1]; or test -z "$data"
                    if __cb_clipboard_has_type text/html
                        set data (__cb_clipboard_read_type text/html | string collect -N)
                        set data (__cb_plain -- $data | string collect -N)
                    else
                        __cb_err "cb paste: clipboard is empty or unavailable"
                        return 1
                    end
                end

                if set -q _flag_plain
                    set -l popts
                    set -q _flag_ascii; and set -a popts --ascii
                    set -q _flag_unescape; and set -a popts --unescape
                    set -q _flag_no_markdown; and set -a popts --no-markdown
                    set -q _flag_no_html; and set -a popts --no-html
                    set data (__cb_plain $popts -- $data | string collect -N)
                end

                if set -q _flag_raw
                    printf '%s' $data
                else
                    set -l nopts
                    set -q _flag_trim_trailing; and set -a nopts --trim-trailing
                    set data (__cb_normalize $nopts -- $data | string collect -N)
                    printf '%s\n' $data
                end
                return 0
            end

            # A binary clipboard flavour cannot travel through Fish strings.
            if not __cb_clipboard_has_text
                set -l bin (__cb_clipboard_binary_type 2>/dev/null)
                if test -n "$bin"
                    set -l force 0
                    set -q _flag_force; and set force 1
                    if test -e "$target"; and test $force -eq 0
                        if not __cb_confirm "$target"
                            __cb_err "aborted"
                            return 1
                        end
                    end
                    __cb_clipboard_write_binary_to_file $target
                    or begin
                        __cb_err "cb paste: cannot write binary clipboard data"
                        return 1
                    end
                    if set -q _flag_executable
                        chmod +x -- $target
                    end
                    return 0
                end
            end

            if set -q _flag_mkdir
                if string match -q '*/' -- $target; or test -d "$target"
                    mkdir -p -- $target
                    or begin
                        __cb_err "cb paste: cannot create directory: $target"
                        return 1
                    end
                    set -l name clipboard.txt
                    switch "$_flag_shebang"
                        case fish
                            set name script.fish
                        case bash sh
                            set name script.sh
                        case python py
                            set name script.py
                        case node js
                            set name script.js
                    end
                    set -l base (string replace -r '/+$' '' -- $target)
                    set target "$base/$name"
                else
                    set -l parent (dirname -- $target)
                    mkdir -p -- $parent
                    or begin
                        __cb_err "cb paste: cannot create directory: $parent"
                        return 1
                    end
                end
            end

            set -l data (__cb_clipboard_read_text | string collect -N)
            set -l st $pipestatus[1]
            if test $st -ne 0; or not set -q data[1]; or test -z "$data"
                # A clipboard with only HTML is common in browsers.
                if __cb_clipboard_has_type text/html
                    set data (__cb_clipboard_read_type text/html | string collect -N)
                    set data (__cb_plain -- $data | string collect -N)
                else
                    __cb_err "cb paste: clipboard is empty or unavailable"
                    return 1
                end
            end

            if set -q _flag_plain
                set -l popts
                set -q _flag_ascii; and set -a popts --ascii
                set -q _flag_unescape; and set -a popts --unescape
                set -q _flag_no_markdown; and set -a popts --no-markdown
                set -q _flag_no_html; and set -a popts --no-html
                set data (__cb_plain $popts -- $data | string collect -N)
            end

            if set -q _flag_shebang
                set -l sb (__cb_shebang $_flag_shebang)
                or begin
                    __cb_err "cb paste: unknown shebang type: $_flag_shebang (fish, bash, sh, python, node, ruby)"
                    return 1
                end
                set data (printf '%s\n\n%s' $sb $data | string collect -N)
            end

            set -l add_newline 1
            if not set -q _flag_raw
                set -l nopts
                set -q _flag_trim_trailing; and set -a nopts --trim-trailing
                set data (__cb_normalize $nopts -- $data | string collect -N)
            else
                set add_newline 0
            end

            set -l force 0
            set -q _flag_force; and set force 1

            set -l wopts
            test $add_newline -eq 1; and set -a wopts --newline
            __cb_write $wopts $target $data $force
            or return 1

            if set -q _flag_executable
                chmod +x -- $target
            else if __cb_should_exec $target
                chmod +x -- $target
            end

            if set -q _flag_edit
                if set -q EDITOR; and test -n "$EDITOR"
                    set -l editor (string split -n ' ' -- $EDITOR)
                    command $editor -- $target
                else
                    vi -- $target
                end
            end

        case clean
            argparse -n "cb clean" \
                "h/help" \
                "i/in-place" \
                "check" \
                "ascii" \
                "unescape" \
                "no-markdown" \
                "no-html" \
                -- $argv
            or return 1

            if set -q _flag_help
                __cb_help clean
                return 0
            end

            set -l popts
            set -q _flag_ascii; and set -a popts --ascii
            set -q _flag_unescape; and set -a popts --unescape
            set -q _flag_no_markdown; and set -a popts --no-markdown
            set -q _flag_no_html; and set -a popts --no-html

            if set -q _flag_in_place; and test (count $argv) -eq 0
                __cb_err "cb clean: --in-place requires a file"
                return 1
            end

            # No file: stdin, or the clipboard when interactive.
            if test (count $argv) -eq 0
                set -f data
                if isatty stdin
                    set data (__cb_clipboard_read_text | string collect -N)
                    set -l st $pipestatus[1]
                    if test $st -ne 0; or not set -q data[1]
                        __cb_err "cb clean: clipboard is empty or unavailable"
                        return 1
                    end
                else
                    __cb_read_stdin
                    set data "$__cb_stdin_data"
                    set -e -g __cb_stdin_data
                end

                set data (__cb_plain $popts -- $data | string collect -N)
                set data (__cb_normalize -- $data | string collect -N)

                if set -q _flag_check
                    test -z "$data"; and return 0
                    return 1
                end
                printf '%s\n' $data
                return 0
            end

            set -l changed 0
            for path in $argv
                if not test -f "$path"
                    __cb_err "cb clean: no such file: $path"
                    return 1
                end

                read -zf original < "$path"
                set -f data "$original"
                set data (__cb_plain $popts -- $data | string collect -N)
                set data (__cb_normalize -- $data | string collect -N)

                # A trailing newline does not count as a change: files are
                # written back with one, like text editors do.
                set -l original_body (string replace -ra '\n+$' '' -- $original | string collect)
                set -l file_changed 0
                if test "$data" != "$original_body"
                    set file_changed 1
                    set changed 1
                end

                if set -q _flag_check
                    if test $file_changed -eq 1
                        printf '%s\n' $path
                    end
                else if set -q _flag_in_place
                    if test $file_changed -eq 1
                        __cb_write --newline "$path" "$data" 1
                        or return 1
                    end
                else
                    printf '%s\n' $data
                end
            end

            if set -q _flag_check; and test $changed -eq 1
                return 1
            end

        case wd cwd path
            argparse -n "cb wd" "h/help" -- $argv
            or return 1

            if set -q _flag_help
                __cb_help wd
                return 0
            end

            if test (count $argv) -gt 1
                __cb_err "cb wd: expected at most one path argument"
                return 1
            end

            set -l p .
            test (count $argv) -eq 1; and set p $argv[1]

            if not test -e "$p"
                __cb_err "cb wd: no such path: $p"
                return 1
            end

            realpath -- $p | __cb_clipboard_copy_text
            return $status

        case "*"
            __cb_err "cb: unknown command: $cmd"
            __cb_err "run cb --help for usage"
            return 1

    end
end
