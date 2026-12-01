zmodload -F zsh/stat b:zstat

typeset -g _zesthue_prompt_file="${XDG_CONFIG_HOME:-$HOME/.config}/ohmyposh/zesthue.omp.json"
typeset -g _zesthue_prompt_base="${XDG_CONFIG_HOME:-$HOME/.config}/zesthue/prompt.omp.json"
typeset -g _zesthue_prompt_stamp=

_zesthue_prompt_sync() {
    local config=$_zesthue_prompt_file stamp
    local -a generated base
    [[ -f $config ]] || config=$_zesthue_prompt_base
    zstat -A generated +mtime -- $config 2>/dev/null
    zstat -A base +mtime -- $_zesthue_prompt_base 2>/dev/null
    stamp="$config:${generated[1]}:${base[1]}"
    [[ $stamp == $_zesthue_prompt_stamp ]] && return
    _zesthue_prompt_stamp=$stamp
    eval "$(oh-my-posh init zsh --config $config)"
}

_zesthue_prompt_sync
precmd_functions=(_zesthue_prompt_sync ${precmd_functions:#_zesthue_prompt_sync})
