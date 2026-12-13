function __cb_shebang --description "Map a language name to a shebang line"

    switch $argv[1]
        case fish
            echo '#!/usr/bin/env fish'
        case bash sh
            echo '#!/usr/bin/env bash'
        case python py
            echo '#!/usr/bin/env python3'
        case node js
            echo '#!/usr/bin/env node'
        case ruby rb
            echo '#!/usr/bin/env ruby'
        case '*'
            return 1
    end
end
