if [[ -o interactive ]]; then
  export ZSH_COMPDUMP="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompdump"
fi

# Register Bun's #compdef file before Zim initializes completion.
if [[ -r "$BUN_INSTALL/_bun" ]]; then
  fpath=("$BUN_INSTALL" $fpath)
fi

# Rebuild Zim only from the locally installed, verified manager.
if [[ -r "$ZIM_HOME/zimfw.zsh" &&
      ( ! -r "$ZIM_HOME/init.zsh" || "$ZIM_CONFIG_FILE" -nt "$ZIM_HOME/init.zsh" ) ]]; then
  source "$ZIM_HOME/zimfw.zsh" init
fi

# Initialize modules when bootstrap has completed.
if [[ -r "$ZIM_HOME/init.zsh" ]]; then
  source "$ZIM_HOME/init.zsh"
fi

# Aliases
alias zshrc="source $XDG_CONFIG_HOME/zsh/.zshrc"
if [[ "$(uname -s)" == Linux ]] && command -v gio >/dev/null 2>&1; then
  alias open="gio open"
fi

# fnm
if command -v fnm >/dev/null 2>&1; then
  eval "$(command fnm env --use-on-cd --shell zsh)"
fi

if command -v wt >/dev/null 2>&1; then
  eval "$(command wt config shell init zsh)"
fi
