#!/usr/bin/env bash
# Lay out the three X outputs before oxwm/GNOME starts.
#
# oxwm 0.12.0 crashes in updateGeom() when RandR changes the root geometry
# while the WM is running, so this must stay in GDM sessionCommands rather than
# in an oxwm autostart/keybinding.
set -uo pipefail

# Physical left-to-right order on pc (connector names from `xrandr --query`):
#   HDMI-1-2 = left   (PL2280H)
#   HDMI-1   = middle (PL2480H)
#   DP-1-2   = right  (PL2280H)
# The two GPUs + AutoBindGPU do not give a reliable left-to-right order, so pin
# it here. This is X11/oxwm only; niri/Wayland is configured separately.
MONITOR_ORDER=(HDMI-1-2 HDMI-1 DP-1-2)

log() {
    printf 'oxwm-monitors: %s\n' "$*" >&2
}

case "${XDG_SESSION_TYPE:-x11}" in
    wayland) exit 0 ;;
esac

XRANDR=${XRANDR:-xrandr}
command -v "$XRANDR" >/dev/null 2>&1 || exit 0

providers="$($XRANDR --listproviders 2>/dev/null || true)"
if [[ -n "$providers" ]]; then
    source_ids=()
    sink_ids=()

    while IFS= read -r line; do
        id="$(awk '{print $4}' <<<"$line")"
        [[ "$id" =~ ^0x[[:xdigit:]]+$ ]] || continue
        [[ "$line" == *"Source Output"* ]] && source_ids+=("$id")
        [[ "$line" == *"Sink Output"* ]] && sink_ids+=("$id")
    done <<<"$providers"

    # AutoBindGPU normally does this already; repeat it only when two distinct
    # providers exist, so an undriven second GPU output becomes available.
    source_id=""
    sink_id=""
    if ((${#source_ids[@]} > 0 && ${#sink_ids[@]} > 0)); then
        for id in "${source_ids[@]}"; do
            for candidate in "${sink_ids[@]}"; do
                if [[ "$candidate" != "$id" ]]; then
                    source_id="$id"
                    sink_id="$candidate"
                    break 2
                fi
            done
        done
    fi

    if [[ -n "$source_id" && -n "$sink_id" ]]; then
        log "binding provider $sink_id to output source $source_id"
        $XRANDR --setprovideroutputsource "$sink_id" "$source_id" 2>/dev/null \
            || log "provider bind failed; continuing with available outputs"
        sleep 0.3
    fi
fi

query="$($XRANDR --query 2>/dev/null || true)"
[[ -n "$query" ]] || exit 0

mapfile -t outputs < <(awk '$2 == "connected" {print $1}' <<<"$query")
((${#outputs[@]} > 0)) || exit 0

contains() {
    local needle="$1"
    shift
    local item
    for item in "$@"; do
        [[ "$item" == "$needle" ]] && return 0
    done
    return 1
}

declare -A seen=()
ordered=()
if ((${#MONITOR_ORDER[@]} > 0)); then
    # Start with the pinned physical order, then append any other connected outputs.
    for name in "${MONITOR_ORDER[@]}"; do
        if contains "$name" "${outputs[@]}" && [[ -z "${seen[$name]:-}" ]]; then
            ordered+=("$name")
            seen["$name"]=1
        fi
    done
    log "using physical order: ${ordered[*]}"
else
    current_primary="$(awk '$2 == "connected" && / primary/ {print $1; exit}' <<<"$query")"
    preferred=(HDMI-A-1 HDMI-1 HDMI-A-3 HDMI-3 DP-1 DP-2 DP-3 HDMI-A-2 HDMI-2 eDP-1 eDP)
    if [[ -n "$current_primary" ]] && contains "$current_primary" "${outputs[@]}"; then
        ordered+=("$current_primary")
        seen["$current_primary"]=1
    fi
    for name in "${preferred[@]}"; do
        for output in "${outputs[@]}"; do
            if [[ "$output" == "$name" && -z "${seen[$output]:-}" ]]; then
                ordered+=("$output")
                seen["$output"]=1
            fi
        done
    done
fi

while IFS= read -r output; do
    [[ -n "$output" && -z "${seen[$output]:-}" ]] || continue
    ordered+=("$output")
    seen["$output"]=1
done < <(printf '%s\n' "${outputs[@]}" | sort)

previous=""
for output in "${ordered[@]}"; do
    if [[ -z "$previous" ]]; then
        # --pos takes "XxY" (e.g. 0x0), NOT "0 0".
        log "enabling $output (left) at 0x0"
        $XRANDR --output "$output" --auto --primary --pos 0x0 2>/dev/null \
            || log "could not configure $output"
    else
        log "enabling $output right of $previous"
        $XRANDR --output "$output" --auto --right-of "$previous" 2>/dev/null \
            || log "could not configure $output"
    fi
    previous="$output"
done
