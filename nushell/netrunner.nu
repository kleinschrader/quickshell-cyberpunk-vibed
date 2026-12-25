# Nushell in the colours of the shell (see config/Theme.qml).
# Use it by adding this line to ~/.config/nushell/config.nu:
#   source ~/.config/quickshell/nushell/netrunner.nu

const nr = {
    red: "#ff5a50", red_mid: "#d04d47", red_dim: "#5c2424", grey: "#aa736e"
    cyan: "#5ef6ff", yellow: "#fcee0a", green: "#35d08a", blue: "#5b9dff", pink: "#f0609e", text: "#ffd8d2"
}

# ---------------------------------------------------------------- prompt
# ~/folder  branch*  >        The > turns yellow after something failed.

def nr-git []: nothing -> string {
    if (which git | is-empty) { return "" }
    # Untracked files are left out, looking for them is slow in big repositories
    let status = do { ^git --no-optional-locks status --porcelain=v2 --branch -uno } | complete
    if $status.exit_code != 0 { return "" }
    let lines = $status.stdout | lines
    let branch = $lines | where $it starts-with "# branch.head " | first | str replace "# branch.head " ""
    let changed = $lines | any { not ($in starts-with "#") }
    $"  (ansi $nr.red_mid)($branch)(if $changed { $'(ansi $nr.yellow)*' })"
}

$env.PROMPT_COMMAND = {||
    let home = $nu.home-dir
    let folder = if $env.PWD == $home { "~" } else if ($env.PWD starts-with $"($home)/") {
        $env.PWD | str replace $home "~"
    } else { $env.PWD }
    let host = if "SSH_CONNECTION" in $env { $"(ansi $nr.yellow)(sys host | get hostname)  " } else { "" }
    $"($host)(ansi { fg: $nr.cyan attr: b })($folder)(ansi reset)(nr-git)(ansi reset)  "
}

# How long it took, if that was a while, and the exit code if it failed
$env.PROMPT_COMMAND_RIGHT = {||
    let ms = $env.CMD_DURATION_MS? | default "0" | into int
    let took = if $ms >= 2000 { $"(ansi $nr.grey)($ms // 1000 * 1sec)" } else { "" }
    let code = $env.LAST_EXIT_CODE? | default 0
    let failed = if $code != 0 { $"(ansi $nr.yellow)($code)" } else { "" }
    [$took $failed] | where $it != "" | str join "  "
}

$env.PROMPT_INDICATOR = {||
    $"(ansi (if ($env.LAST_EXIT_CODE? | default 0) == 0 { $nr.red } else { $nr.yellow }))> (ansi reset)"
}
$env.PROMPT_MULTILINE_INDICATOR = $"(ansi $nr.red_dim)| (ansi reset)"

# ---------------------------------------------------------------- tables and typing

$env.config.table.mode = "single"
$env.config.highlight_resolved_externals = true # commands that don't exist stay red

$env.config.color_config = $env.config.color_config | merge {
    separator: $nr.red_dim
    header: { fg: $nr.red attr: b }
    row_index: $nr.red_mid
    empty: $nr.grey
    hints: $nr.grey
    search_result: { fg: "#0d0709" bg: $nr.yellow }

    string: $nr.text
    int: $nr.cyan
    float: $nr.cyan
    filesize: $nr.cyan
    duration: $nr.cyan
    datetime: $nr.grey
    bool: $nr.yellow
    nothing: $nr.grey

    shape_internalcall: { fg: $nr.cyan attr: b }
    shape_external: $nr.red
    shape_external_resolved: { fg: $nr.cyan attr: b }
    shape_externalarg: $nr.text
    shape_keyword: { fg: $nr.red attr: b }
    shape_flag: $nr.blue
    shape_pipe: { fg: $nr.red attr: b }
    shape_redirection: { fg: $nr.red attr: b }
    shape_operator: $nr.yellow
    shape_string: $nr.green
    shape_raw_string: $nr.green
    shape_string_interpolation: $nr.green
    shape_int: $nr.pink
    shape_float: $nr.pink
    shape_bool: $nr.yellow
    shape_variable: $nr.blue
    shape_vardecl: $nr.blue
    shape_filepath: $nr.text
    shape_directory: $nr.text
    shape_garbage: { fg: "#0d0709" bg: $nr.red }
}

# File names in ls: folders cyan, programs green, links pink, archives and media quiet
$env.LS_COLORS = [
    "di=1;38;2;94;246;255" "ex=38;2;53;208;138" "ln=38;2;240;96;158" "or=38;2;13;7;9;48;2;255;90;80"
    "fi=0" "pi=38;2;252;238;10" "so=38;2;252;238;10" "bd=38;2;252;238;10" "cd=38;2;252;238;10"
    ...("zip tar gz xz zst bz2 7z rar png jpg jpeg webp gif svg mp3 flac ogg wav mp4 mkv webm pdf"
        | split row " " | each { $"*.($in)=38;2;170;115;110" })
] | str join ":"
