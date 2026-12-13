function __cb_annotate --description "Annotate a clipboard image with satty or a fallback"

    # exit 0 = annotated and copied back to the clipboard
    # exit 3 = clipboard holds no image, caller should print it
    # exit 1 = no annotator installed, or annotation failed

    set -l tmpdir /tmp
    if set -q TMPDIR; and test -d "$TMPDIR"
        set tmpdir $TMPDIR
    end

    set -l tmpdir (mktemp -d "$tmpdir/cbp.XXXXXX" 2>/dev/null)
    or return 1
    set -l tmp "$tmpdir/image.png"

    if not __cb_clipboard_write_binary_to_file $tmp
        fish_clipboard_paste > $tmp
        or begin
            rm -rf -- $tmpdir
            return 1
        end
    end

    if not type -q file
        rm -rf -- $tmpdir
        return 3
    end

    set -l mime (file -b --mime-type -- $tmp)

    if not string match -qr '^image/' -- "$mime"
        rm -rf -- $tmpdir
        return 3
    end

    set -l out "$tmpdir/annotated.png"

    # satty is preferred; swappy and flameshot are graceful fallbacks
    if type -q satty
        satty --filename $tmp --output-filename $out
    else if type -q swappy
        swappy -f $tmp -o $out
    else if type -q flameshot
        flameshot gui --path $out
    else
        rm -rf -- $tmpdir
        __cb_err "no annotator found; install satty, swappy, or flameshot"
        __cb_err "or use: cb paste <file> to write the raw clipboard"
        return 1
    end

    if not test -s "$out"
        rm -rf -- $tmpdir
        return 1
    end

    __cb_clipboard_copy_file $out
    set -l st $status

    rm -rf -- $tmpdir
    return $st
end
