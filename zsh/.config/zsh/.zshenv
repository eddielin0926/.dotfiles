skip_global_compinit=1  # avoid compinit being called twice in zimfw

# load shared env
[ -r "$HOME/.config/shell/env" ] && . "$HOME/.config/shell/env"
