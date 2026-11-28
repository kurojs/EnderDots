if status is-interactive
    set fish_greeting
    starship init fish | source

    zoxide init fish | source
    atuin init fish | source
    # Coffee & Tea Review syntax colors
    set fish_color_command 5fd0c6
    set fish_color_param c98fdc
    set fish_color_error ef7fa7
    set fish_color_autosuggestion 5c6170
    set fish_color_comment 5c6170
    set fish_color_operator b8dcff
    set fish_color_escape d8a8e5
    set fish_color_redirection b8dcff
    set fish_color_valid_path --underline
    # Fish abbreviations (expand inline)
    abbr -a gc 'git commit'
    abbr -a gca 'git commit --amend'
    abbr -a gp 'git push'
    abbr -a gpf 'git push --force-with-lease'
    abbr -a gl 'git log --oneline --graph'
    abbr -a gs 'git status'
    abbr -a gd 'git diff'
    abbr -a ga 'git add'
    abbr -a gco 'git checkout'
    abbr -a gb 'git branch'
    abbr -a lg lazygit
end

alias pamcan pacman
alias ls 'eza --icons'
alias clear "printf '\033[2J\033[3J\033[1;1H'"
alias q 'qs -c ii'
alias setwallpaper '$HOME/.config/hypr/scripts/wallpaper.sh set'

# opencode
fish_add_path /home/kuro/.opencode/bin

# Local binaries
fish_add_path /home/kuro/.local/bin

# Cargo
fish_add_path /home/kuro/.cargo/bin

fish_add_path /home/kuro/.spicetify
fish_add_path $HOME/.npm-global/bin

# OpenClaw Completion
test -f "/home/kuro/.openclaw/completions/openclaw.fish"; and source "/home/kuro/.openclaw/completions/openclaw.fish"


# Added by Antigravity CLI installer
set -gx PATH "/home/kuro/.local/bin" $PATH

# bun
set --export BUN_INSTALL "$HOME/.bun"
set --export PATH $BUN_INSTALL/bin $PATH