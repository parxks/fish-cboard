complete -c cb -f
complete -c cb -n "not __fish_seen_subcommand_from copy yank paste clean wd cwd path" -a "copy yank paste clean wd cwd path" -d "fish-cboard command"

complete -c cb -n "__fish_seen_subcommand_from copy yank paste clean wd cwd path" -l help -s h -d "show help"

complete -c cb -n "__fish_seen_subcommand_from paste" \
    -l plain -s P -d "convert Markdown/HTML/Unicode to plain text" \
    -l ascii -d "transliterate accents to ASCII" \
    -l unescape -d "decode literal escape sequences" \
    -l no-markdown -d "keep Markdown markers" \
    -l no-html -d "keep HTML tags" \
    -l executable -s x -d "make executable" \
    -l force -s f -d "overwrite without prompt" \
    -l edit -s e -d "open editor after writing" \
    -l raw -s r -d "disable normalization" \
    -l trim-trailing -d "remove trailing whitespace" \
    -l shebang -s s -a "fish bash sh python node ruby" -d "prepend a shebang" \
    -l mkdir -s p -d "create parent directories" \
    -l annotate -d "annotate an image clipboard"

complete -c cb -n "__fish_seen_subcommand_from clean" \
    -l in-place -s i -d "rewrite files in place" \
    -l check -d "list files that would change" \
    -l ascii -d "transliterate accents to ASCII" \
    -l unescape -d "decode literal escape sequences" \
    -l no-markdown -d "keep Markdown markers" \
    -l no-html -d "keep HTML tags"

complete -c cb -n "__fish_seen_subcommand_from clean" -a "(__fish_complete_path)"
