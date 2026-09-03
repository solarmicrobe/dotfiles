#!/bin/bash
# Deliver Claude Code notifications to Warp from inside tmux.
#
# tmux swallows bare OSC sequences, so every sequence is wrapped in DCS
# passthrough (needs tmux 3.3+ with `allow-passthrough on`). Warp listens on
# OSC 777, not OSC 9. Outside tmux this exits immediately and Claude Code plus
# the warp plugin handle notification natively.
#
# Registered for the Notification and Stop hook events in ~/.claude/settings.json.

[ -z "$TMUX" ] && exit 0

input=$(cat)

hook_event=$(printf '%s' "$input" | jq -r '.hook_event_name // "Notification"' 2>/dev/null)
cwd=$(printf '%s' "$input" | jq -r '.cwd // empty' 2>/dev/null)
project=""
[ -n "$cwd" ] && project=$(basename "$cwd")

case "$hook_event" in
    Stop)
        event_key="stop"
        summary="Turn complete"
        ;;
    *)
        event_key=$(printf '%s' "$input" | jq -r '.notification_type // "unknown"' 2>/dev/null)
        summary=$(printf '%s' "$input" | jq -r '.message // empty' 2>/dev/null)
        ;;
esac
[ -z "$summary" ] && summary="Claude Code"

# $1 = title, $2 = body. ESC is doubled inside the DCS payload, per tmux(1).
# Hook stdout is captured by Claude Code, so the sequence must go to /dev/tty.
emit() {
    printf '\033Ptmux;\033\033]777;notify;%s;%s\007\033\\' "$1" "$2" > /dev/tty 2>/dev/null || true
}

# Rich agent-tab payload when Warp advertises the CLI-agent protocol. Inside
# tmux that requires WARP_CLI_AGENT_PROTOCOL_VERSION in update-environment;
# without it we fall back to a plain notification.
payload_builder=$(ls -1d "$HOME"/.claude/plugins/cache/claude-code-warp/warp/*/scripts/build-payload.sh 2>/dev/null | sort -V | tail -1)
if [ -n "${WARP_CLI_AGENT_PROTOCOL_VERSION:-}" ] && [ -r "$payload_builder" ]; then
    # shellcheck source=/dev/null
    source "$payload_builder"
    emit "warp://cli-agent" "$(build_payload "$input" "$event_key" --arg summary "$summary")"
    exit 0
fi

title="Claude Code"
[ -n "$project" ] && title="Claude Code · $project"
emit "$title" "${summary//[$'\033\a']/}"
