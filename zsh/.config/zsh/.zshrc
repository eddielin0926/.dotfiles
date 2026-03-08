if [[ -o interactive ]]; then
  export ZSH_COMPDUMP="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompdump"
fi

ZIM_CONFIG_FILE="$ZDOTDIR/.zimrc"
ZIM_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/zim"

# Download zimfw plugin manager if missing.
if [[ ! -e ${ZIM_HOME}/zimfw.zsh ]]; then
  curl -fsSL --create-dirs -o ${ZIM_HOME}/zimfw.zsh \
      https://github.com/zimfw/zimfw/releases/latest/download/zimfw.zsh
fi

# Install missing modules and update ${ZIM_HOME}/init.zsh if missing or outdated.
if [[ ! ${ZIM_HOME}/init.zsh -nt ${ZIM_CONFIG_FILE:-${ZDOTDIR:-${HOME}}/.zimrc} ]]; then
  source ${ZIM_HOME}/zimfw.zsh init
fi

# Initialize modules.
source ${ZIM_HOME}/init.zsh
eval "$(/home/eddie/.local/bin/mise activate zsh)"

# opencode
export PATH=/home/eddie/.opencode/bin:$PATH
if [[ -f ~/.config/opencode/env ]]; then
  source ~/.config/opencode/env
fi

# Alias
alias zshrc="source $XDG_CONFIG_HOME/zsh/.zshrc"
alias ll="eza -l --icons"
alias la="eza -la --icons"
alias lg="eza -l --icons --git "
alias tree="eza --tree --git-ignore"
