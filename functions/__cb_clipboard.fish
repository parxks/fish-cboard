function __cb_clipboard_backend --description "Detect the clipboard backend"
    if set -q WAYLAND_DISPLAY; and type -q wl-paste
        echo wl
    else if set -q DISPLAY; and type -q xclip
        echo xclip
    else if type -q pbpaste
        echo pbpaste
    else
        return 1
    end
end

function __cb_clipboard_types --description "List available clipboard MIME types"
    switch (__cb_clipboard_backend)
        case wl
            wl-paste --list-types 2>/dev/null
        case xclip
            xclip -selection clipboard -o -t TARGETS 2>/dev/null
        case '*'
            return 1
    end
end

function __cb_clipboard_has_type --description "Check whether the clipboard offers a MIME type"
    set -l wanted $argv[1]
    set -l types (__cb_clipboard_types)
    or return 1
    contains -- $wanted $types
end

function __cb_clipboard_has_text --description "Check whether the clipboard has a plain text flavour"
    set -l types (__cb_clipboard_types)
    or return 1
    for t in $types
        if string match -qr '^(text/plain|UTF8_STRING|STRING|TEXT)$' -- $t
            return 0
        end
    end
    return 1
end

function __cb_clipboard_read_type --description "Read one clipboard flavour to stdout"
    set -l type $argv[1]
    switch (__cb_clipboard_backend)
        case wl
            wl-paste --no-newline --type $type 2>/dev/null
        case xclip
            xclip -selection clipboard -t $type -o 2>/dev/null
        case '*'
            return 1
    end
end

function __cb_clipboard_read_text --description "Read clipboard text as one string"
    # Use Fish's own function when possible: it handles Wayland, X11, macOS
    # and Windows and already avoids feeding text back to an interactive
    # line editor when stdout is redirected.
    if type -q fish_clipboard_paste
        set -l data (fish_clipboard_paste | string collect -N)
        set -l st $pipestatus[1]
        if test $st -eq 0; and set -q data[1]
            printf '%s' $data
            return 0
        end
    end

    # Fall back to a direct backend read.
    switch (__cb_clipboard_backend)
        case wl
            set -l data (wl-paste --no-newline 2>/dev/null | string collect -N)
            set -l st $pipestatus[1]
        case xclip
            set -l data (xclip -selection clipboard -o 2>/dev/null | string collect -N)
            set -l st $pipestatus[1]
        case pbpaste
            set -l data (pbpaste 2>/dev/null | string collect -N)
            set -l st $pipestatus[1]
        case '*'
            return 1
    end

    test $st -eq 0; or return 1
    set -q data[1]; or return 1
    printf '%s' $data
end

function __cb_clipboard_copy_text --description "Copy text from stdin"
    if type -q fish_clipboard_copy
        fish_clipboard_copy
    else
        switch (__cb_clipboard_backend)
            case wl
                wl-copy 2>/dev/null
            case xclip
                xclip -selection clipboard
            case pbpaste
                pbcopy
            case '*'
                return 1
        end
    end
end

function __cb_clipboard_binary_type --description "Return the best non-text clipboard MIME type"
    set -l types (__cb_clipboard_types)
    or return 1
    for t in $types
        if string match -qr '^(image|audio|video|application)/' -- $t; and not string match -q 'text/*' -- $t
            # HTML and other XML application types are handled as text.
            if string match -qr '^application/(xhtml\+xml|xml|json|javascript)$' -- $t
                continue
            end
            echo $t
            return 0
        end
    end
    return 1
end

function __cb_clipboard_write_binary_to_file --description "Stream a binary clipboard flavour into a file"
    set -l file $argv[1]
    set -l type (__cb_clipboard_binary_type)
    or return 1

    switch (__cb_clipboard_backend)
        case wl
            wl-paste --type $type > $file 2>/dev/null
        case xclip
            xclip -selection clipboard -t $type -o > $file 2>/dev/null
        case pbpaste
            pbpaste > $file 2>/dev/null
        case '*'
            return 1
    end

    test -s "$file"
end

function __cb_clipboard_copy_file --description "Copy a file, preserving binary content when possible"
    set -l path $argv[1]

    if not test -f "$path"
        __cb_err "no such file: $path"
        return 1
    end

    set -l mime
    if type -q file
        set mime (file -b --mime-type -- $path 2>/dev/null)
    end

    if test -z "$mime"; or string match -qr '^text/' -- $mime; or test "$mime" = application/json; or test "$mime" = application/xml
        __cb_clipboard_copy_text < "$path"
        return $status
    end

    switch (__cb_clipboard_backend)
        case wl
            wl-copy --type $mime < "$path" 2>/dev/null
        case xclip
            xclip -selection clipboard -t $mime -i < "$path" 2>/dev/null
        case '*'
            __cb_err "cannot copy binary data on this clipboard backend"
            return 1
    end
end
