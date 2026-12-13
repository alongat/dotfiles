# Restored Rex blocks start a shell. Resume a saved command or agent before the first prompt.
if [[ -n ${REX_BLOCK:-} && -z ${CLAUDECODE:-} && -z ${REX_AGENT_NO_RESUME:-} &&
      ${HERDR_ENV:-} != 1 ]] && ! declare -F _rex_autoresume >/dev/null; then
    _rex_autoresume() {
        local index
        for index in "${!PROMPT_COMMAND[@]}"; do
            if [[ ${PROMPT_COMMAND[index]} == _rex_autoresume ]]; then
                unset 'PROMPT_COMMAND[index]'
                break
            fi
        done
        unset -f _rex_autoresume

        local uuid="${REX_BLOCK#block:}"
        local keep="$HOME/.local/state/rex-keep/$uuid"
        if [[ -f "$keep" ]]; then
            source "$keep"
            return 0
        fi

        local state="${REX_AGENTS_STATE_DIR:-$HOME/.local/state/rex-agents}"
        local redirect="$HOME/.local/state/rex-agents/redirect/$uuid"
        local bin="$DOTFILES_ROOT/rex/bin"
        if [[ -f "$redirect" ]]; then
            state=$(<"$redirect")
        fi
        if [[ -f "$state/agents/$uuid.json" ]] && REX_AGENTS_STATE_DIR="$state" "$bin/rex-agents" should-resume "$REX_BLOCK"; then
            export REX_AGENTS_STATE_DIR="$state"
            exec "$bin/rex-agent"
        fi
    }

    PROMPT_COMMAND=(_rex_autoresume "${PROMPT_COMMAND[@]}")
fi
