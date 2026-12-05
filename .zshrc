export ZSH="$HOME/.oh-my-zsh"
export ZSH_CUSTOM="$HOME/.config/zsh"

ZSH_THEME="fishy"
plugins=(
  git
  sudo
  # seedee
  zsh-eza
  fzf-tab
  fzf-dir-navigator
  # fzf-tab-source
  zsh-history-substring-search
  zsh-autosuggestions
  zsh-fzf-history-search
  colored-man-pages
  zsh-syntax-highlighting
)
# zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --color=always $realpath'
zstyle ':fzf-tab:complete:commands' fzf-preview ''

source $ZSH/oh-my-zsh.sh
source /usr/share/nvm/init-nvm.sh
export LANG=en_US.UTF-8
export ARCHFLAGS="-arch x86_64"
export TERM=xterm-kitty
# export CODEX_HOME="$HOME/.codex"

export MANGOHUD_CONFIGFILE="~/.config/MangoHud/MangoHud.conf"
export JAVA_HOME="/usr/bin/jdk-25.0.2"
export PATH="$JAVA_HOME/bin:$PATH"
export PATH="$PATH:$HOME/.dotnet"
export PATH="$PATH:$HOME/.scripts"
export PATH="$PATH:$HOME/.cargo/bin"
export PATH="$PATH:/opt/cuda/bin"

ranger_cd() {
    local temp_file="$(mktemp -t "ranger_cd.XXXXXXXXXX")"
    
    # Używamy 'command ranger', aby pominąć ewentualne zapętlenia aliasów
    command ranger --choosedir="$temp_file" -- "${@:-$PWD}"
    
    if [[ -f "$temp_file" ]]; then
        local target_dir="$(cat "$temp_file")"
        if [[ -n "$target_dir" ]] && [[ "$target_dir" != "$PWD" ]]; then
            cd "$target_dir" # To wywoła hook dla zoxide!
        fi
    fi
    rm -f "$temp_file"
}
alias ranger='ranger_cd'

alias killvpn="sudo kill $(pidof openvpn)"
alias godot="godot --single-window"
alias alt="$HOME/git/altserver-arch-linux/alt.sh"
alias ts="tsuzuri"

eval "$(zoxide init zsh)"
