_dotfiles_complete_with_prefix() {
    local completion_function=$1
    shift

    local alias_name=${COMP_WORDS[0]}
    local original_cword=$COMP_CWORD
    local -a original_words=("${COMP_WORDS[@]:1}")
    local prefix_line
    printf -v prefix_line '%q ' "$@"
    prefix_line=${prefix_line% }

    local -a COMP_WORDS=("$@" "${original_words[@]}")
    local COMP_CWORD=$((original_cword + $# - 1))
    local COMP_LINE="$prefix_line${COMP_LINE#"$alias_name"}"
    local COMP_POINT=$((COMP_POINT + ${#prefix_line} - ${#alias_name}))

    "$completion_function" \
        "${COMP_WORDS[0]}" \
        "${COMP_WORDS[COMP_CWORD]}" \
        "${COMP_WORDS[COMP_CWORD - 1]}"
}

if command -v git >/dev/null 2>&1; then
    if ! declare -F __git_complete >/dev/null && [[ -r /usr/share/bash-completion/completions/git ]]; then
        source /usr/share/bash-completion/completions/git
    fi

    if declare -F __git_complete >/dev/null; then
        git_alias_completions=(
            g:__git_main
            gaa:git_add gapa:git_add gau:git_add
            gb:git_branch gba:git_branch gbd:git_branch
            gc:git_commit gcmsg:git_commit gcm:git_commit gcam:git_commit gcad:git_commit
            gco:git_checkout gcp:git_cherry_pick
            gd:git_diff
            gf:git_fetch gfa:git_fetch
            gl:git_log glo:git_log glog:git_log gloga:git_log
            gp:git_push gpf:git_push gpr:git_pull
            grb:git_rebase grba:git_rebase grbc:git_rebase grbi:git_rebase
            grs:git_restore grst:git_restore
            gst:git_status gss:git_status
            gsw:git_switch gswc:git_switch
        )
        for mapping in "${git_alias_completions[@]}"; do
            __git_complete "${mapping%%:*}" "${mapping#*:}"
        done
        unset git_alias_completions mapping
    fi
fi

if command -v kubectl >/dev/null 2>&1; then
    if ! declare -F __start_kubectl >/dev/null; then
        if [[ -r /usr/share/bash-completion/completions/kubectl ]]; then
            source /usr/share/bash-completion/completions/kubectl
        else
            source <(command kubectl completion bash)
        fi
    fi

    _dotfiles_kube_contexts() {
        [[ $COMP_CWORD -eq 1 ]] || return
        mapfile -t COMPREPLY < <(
            compgen -W "$(command kubectl config get-contexts -o name 2>/dev/null)" \
                -- "${COMP_WORDS[COMP_CWORD]}"
        )
    }

    _dotfiles_complete_kubectl_all() {
        _dotfiles_complete_with_prefix __start_kubectl kubectl get all --all-namespaces
    }

    _dotfiles_complete_kubectl_pods() {
        _dotfiles_complete_with_prefix __start_kubectl kubectl get pods
    }

    complete -o default -F __start_kubectl kc
    complete -F _dotfiles_kube_contexts k
    complete -o default -F _dotfiles_complete_kubectl_all kca
    complete -o default -F _dotfiles_complete_kubectl_pods kgp
fi

if command -v zellij >/dev/null 2>&1; then
    _dotfiles_load_zellij_completion() {
        if ! declare -F _zellij >/dev/null; then
            if [[ -r /usr/share/bash-completion/completions/zellij ]]; then
                source /usr/share/bash-completion/completions/zellij
            else
                source <(command zellij setup --generate-completion bash)
            fi
        fi
    }

    _dotfiles_complete_zellij() {
        _dotfiles_load_zellij_completion || return
        _zellij "$@"
    }

    _dotfiles_complete_zellij_attach() {
        _dotfiles_load_zellij_completion || return
        _dotfiles_complete_with_prefix _zellij zellij attach
    }

    _dotfiles_complete_zellij_claude() {
        _dotfiles_load_zellij_completion || return
        _dotfiles_complete_with_prefix \
            _zellij zellij --layout "$DOTFILES_ROOT/zellij/layouts/nvim-claude.kdl"
    }

    _dotfiles_complete_zellij_opencode() {
        _dotfiles_load_zellij_completion || return
        _dotfiles_complete_with_prefix \
            _zellij zellij --layout "$DOTFILES_ROOT/zellij/layouts/nvim-oc.kdl"
    }

    complete -F _dotfiles_complete_zellij zj
    complete -F _dotfiles_complete_zellij_attach za
    complete -F _dotfiles_complete_zellij_claude vz
    complete -F _dotfiles_complete_zellij_opencode voc
fi

if command -v mise >/dev/null 2>&1; then
    _dotfiles_complete_mise() {
        if ! declare -F _usage_complete_mise >/dev/null; then
            source <(command mise completion bash) || return
        fi
        _usage_complete_mise "$@"
    }
    complete -F _dotfiles_complete_mise mise
fi

if command -v herdr >/dev/null 2>&1; then
    _dotfiles_complete_herdr() {
        if ! declare -F _herdr >/dev/null; then
            source <(command herdr completion bash) || return
        fi
        _herdr "$@"
    }
    complete -o bashdefault -o default -F _dotfiles_complete_herdr herdr h
fi

if command -v opencode >/dev/null 2>&1; then
    _dotfiles_complete_opencode() {
        local candidate
        local current=${COMP_WORDS[COMP_CWORD]}
        local -a candidates

        COMPREPLY=()
        mapfile -t candidates < <(
            command opencode --get-yargs-completions "${COMP_WORDS[@]}" 2>/dev/null
        )
        for candidate in "${candidates[@]}"; do
            [[ $candidate == 'mise '* || $candidate == '$0' ]] && continue
            [[ $candidate == "$current"* ]] && COMPREPLY+=("$candidate")
        done
    }

    _dotfiles_complete_opencode_auto() {
        _dotfiles_complete_with_prefix _dotfiles_complete_opencode opencode --auto
    }

    complete -o bashdefault -o default -F _dotfiles_complete_opencode opencode
    complete -o bashdefault -o default -F _dotfiles_complete_opencode_auto c
fi

if command -v carapace >/dev/null 2>&1; then
    for command_name in carapace go gofmt node rustc; do
        if command -v "$command_name" >/dev/null 2>&1 && ! complete -p "$command_name" >/dev/null 2>&1; then
            source <(command carapace "$command_name" bash)
        fi
    done
    unset command_name
fi
