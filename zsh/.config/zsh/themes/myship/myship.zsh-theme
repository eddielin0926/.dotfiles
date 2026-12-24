# vim:et sts=2 sw=2 ft=zsh

_prompt_myship_vimode() {
  case ${KEYMAP} in
    vicmd) print -n '%S%#%s' ;;
    *) print -n '%#' ;;
  esac
}

if (( ! ${+functions[_prompt_myship_keymap_select]} )); then
  functions[_prompt_myship_keymap_select]=${widgets[zle-keymap-select]#user:}'
zle reset-prompt
zle -R'
  zle -N zle-keymap-select _prompt_myship_keymap_select
fi

# Cut branches over 26 chars: first 14 + … + last 11
_prompt_myship_mid() {
  local s=$1
  (( $#s > 26 )) && s[15,-12]='…'
  print -rn -- $s
}

typeset -g VIRTUAL_ENV_DISABLE_PROMPT=1

setopt nopromptbang prompt{cr,percent,sp,subst}

autoload -Uz add-zsh-hook

# Depends on prompt-pwd module to show formatted current directory
if (( ${+functions[prompt-pwd]} )); then
  zstyle ':zim:prompt-pwd:git-root' format '%U%d%u'
else
  functions[prompt-pwd]='print ${(D)PWD}'
fi
# Depends on duration-info module to show last command duration
if (( ${+functions[duration-info-preexec]} && ${+functions[duration-info-precmd]} )); then
  zstyle ':zim:duration-info' format ' took %B%F{yellow}%d%f%b'
  add-zsh-hook preexec duration-info-preexec
  add-zsh-hook precmd duration-info-precmd
fi
# Depends on git-info module to show git information
typeset -gA git_info
if (( ${+functions[git-info]} )); then
  zstyle ':zim:git-info:branch' format '%b'
  zstyle ':zim:git-info:commit' format 'HEAD %F{green}(%c)'
  zstyle ':zim:git-info:action' format ' %F{yellow}(${(U):-%s})'
  zstyle ':zim:git-info' verbose yes
  zstyle ':zim:git-info:indexed' format ' +%i'
  zstyle ':zim:git-info:unindexed' format ' !%I'
  zstyle ':zim:git-info:untracked' format ' ?%u'
  zstyle ':zim:git-info:stashed' format ' \$%S'
  zstyle ':zim:git-info:ahead' format ' >%A'
  zstyle ':zim:git-info:behind' format ' <%B'
  zstyle ':zim:git-info:keys' format \
      'status' '%i%I%u%S%A%B' \
      'prompt' ' on %%B%F{magenta}%b%c%s${git_info[status]:+" %F{red}[${${(e)git_info[status]}# }]"}%f%%b'
  # Skip bare repo roots: their HEAD is not a checked-out branch
  _prompt_myship_git_info() {
    if [[ $(command git rev-parse --is-inside-work-tree 2>/dev/null) == true ]]; then
      git-info
      # git-info's %b expands this variable when the prompt is drawn
      [[ -n ${__GIT_INFO_BRANCH} ]] && __GIT_INFO_BRANCH=$(_prompt_myship_mid ${__GIT_INFO_BRANCH})
    else
      git_info=()
    fi
  }
  add-zsh-hook precmd _prompt_myship_git_info
fi

PS1='
%(3L.%B%F{yellow}(%L)%f%b .)%(!.%B%F{red}%n%f%b in .${SSH_TTY:+"%B%F{yellow}%n%f%b in "})${SSH_TTY:+"%B%F{green}%m%f%b in "}%B%F{cyan}$(prompt-pwd)%f%b${(e)git_info[prompt]}${VIRTUAL_ENV:+" via %B%F{yellow}${VIRTUAL_ENV:t}%f%b"}${duration_info}
%B%(1j.%F{blue}*%f .)%(?.%F{green}.%F{red}%? )$(_prompt_myship_vimode)%f%b '
unset RPS1
