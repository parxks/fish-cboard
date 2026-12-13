# AGENTS.md

## Overview
`fish-cboard` is a lightweight Fish shell plugin providing a unified clipboard workflow utility (`cb`).

## Requirements
- Fish shell >= 3.6
- `fish_clipboard_copy` and `fish_clipboard_paste` (provided by Fish shell clipboard integration)

## Core Command Structure
- **`cb copy`** (alias: `cbc`, `cby`): Copy text, files, or stdin to clipboard.
- **`cb paste`** (alias: `cbp`): Paste clipboard contents to stdout or a file, with options for shebangs (`-s`), making executable (`-x`), creating directories (`-p`), and opening in editor (`-e`).
- **`cb cwd` / `cb wd`** (alias: `cbcwd`): Copy current directory absolute path.
- **`cb path`** (alias: `cbpath`): Copy absolute path of specified file/directory.

## Development & Testing
- No build step or test runner is required; functions are loaded automatically from `functions/` and conf from `conf.d/`.
- Test locally by sourcing functions or running `fish -c "source functions/cb.fish; cb --help"`.
