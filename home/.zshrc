[ -r "$HOME/.cache/matugen/zsh-colors.zsh" ] && source "$HOME/.cache/matugen/zsh-colors.zsh"
: ${ZSH_USER:=#8e9099} ${ZSH_HOST:=#c8c5d0} ${ZSH_PATH:=#e2e2e9} ${ZSH_ACCENT:=#acc7ff}
PROMPT="%F{${ZSH_USER}}%n%f@%F{${ZSH_HOST}}%m%f %F{${ZSH_PATH}}%~%f %F{${ZSH_ACCENT}}❯%f "

HISTFILE=~/.zsh_history
HISTSIZE=50000
SAVEHIST=50000
setopt APPEND_HISTORY INC_APPEND_HISTORY HIST_IGNORE_DUPS HIST_SAVE_NO_DUPS SHARE_HISTORY
setopt AUTO_CD AUTO_PUSHD PUSHD_IGNORE_DUPS
autoload -Uz compinit
compinit
setopt INTERACTIVE_COMMENTS
unsetopt BEEP

alias c='clear'
alias ll='ls -lah'
alias la='ls -A'
alias ..='cd ..'
alias ...='cd ../..'
alias update='sudo pacman -Syu'
alias cleanup='sudo pacman -Rns $(pacman -Qtdq)'

mkcd() {
    mkdir -p "$1" && cd "$1"
}

extract() {
    if [ -f "$1" ]; then
        case "$1" in
            *.tar.gz|*.tgz) tar -xzf "$1" ;;
            *.tar.bz2) tar -xjf "$1" ;;
            *.tar.xz) tar -xJf "$1" ;;
            *.zip) unzip "$1" ;;
            *.7z) 7z x "$1" ;;
            *) echo "Unsupported format" ;;
        esac
    else
        echo "File not found: $1"
    fi
}

export PATH="$HOME/.npm-global/bin:$PATH"
