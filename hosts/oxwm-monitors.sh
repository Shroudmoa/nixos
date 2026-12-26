#!/usr/bin/env bash
# X11/oxwm monitor layout, automated across reboots and hardware changes.
#
# Connector names (HDMI-1, DP-1-2, ...) shuffle on this two-GPU box, so the
# physical left-to-right order is saved by EDID monitor name+serial in
# ~/.config/oxwm/monitor-order (outside this public repo).
#
# One-time setup (repeat whenever you rearrange/swap monitors):
#   bash hosts/oxwm-monitors.sh --setup
#
# Every login/reboot, GDM sessionCommands runs this script with no args BEFORE
# oxwm starts (oxwm 0.12.0 crashes if RandR geometry changes while running).
set -uo pipefail

STATE="${OXWM_MONITOR_ORDER:-${XDG_CONFIG_HOME:-$HOME/.config}/oxwm/monitor-order}"
XRANDR=${XRANDR:-xrandr}
PYTHON3=${PYTHON3:-python3}

log() {
    printf 'oxwm-monitors: %s\n' "$*" >&2
}

# Print "output<TAB>NAME:SERIAL" for outputs with an EDID.
edid_ids() {
    "$XRANDR" --prop --verbose 2>/dev/null | "$PYTHON3" -c '
import sys, binascii
out = None
edid = []
def emit(out, lines):
    if not out or not lines: return
    b = binascii.unhexlify("".join(lines))
    name = serial = ""
    for off in (54, 72, 90, 108):
        if off + 18 > len(b): break
        d = b[off:off+18]
        if d[0] == 0 and d[1] == 0 and d[3] in (0xff, 0xfc):
            val = d[5:18].split(b"\n")[0].split(b"\x00")[0].decode("ascii", "ignore").strip()
            if d[3] == 0xff: serial = val
            if d[3] == 0xfc: name = val
    if name or serial:
        print(out + "\t" + name + ":" + serial)
for line in sys.stdin:
    if line and not line[0].isspace():
        emit(out, edid)
        parts = line.split()
        out = parts[0] if len(parts) > 1 and parts[1] == "connected" else None
        edid = []
    elif out and "\t\t" in line:
        s = line.strip()
        if len(s) == 32 and all(c in "0123456789abcdefABCDEF" for c in s):
            edid.append(s)
emit(out, edid)
' 2>/dev/null || true
}

connected_outputs() {
    "$XRANDR" --query 2>/dev/null | awk '$2 == "connected" {print $1}'
}

if [[ "${1:-}" == --setup ]]; then
    mapfile -t outputs < <(connected_outputs)
    ((${#outputs[@]} > 0)) || { log "no connected outputs"; exit 1; }

    declare -A id_of=()
    while IFS=$'\t' read -r out id; do
        [[ -n "$out" && -n "$id" ]] && id_of["$out"]="$id"
    done < <(edid_ids)

    echo "Connected monitors:"
    i=0
    for out in "${outputs[@]}"; do
        i=$((i + 1))
        printf '  %d) %s  (%s)\n' "$i" "${id_of[$out]:-$out}" "$out"
    done
    printf 'Type their numbers from physical left to right (e.g. 2 3 1): '
    read -r -a picks || exit 1

    chosen=()
    for n in "${picks[@]}"; do
        [[ "$n" =~ ^[0-9]+$ ]] && ((n >= 1 && n <= ${#outputs[@]})) || {
            log "invalid selection: $n"; exit 1;
        }
        out="${outputs[$((n - 1))]}"
        chosen+=("${id_of[$out]:-$out}")
    done
    mkdir -p "$(dirname "$STATE")"
    printf '%s\n' "${chosen[@]}" > "$STATE"
    log "saved order to $STATE"
    exit 0
fi

[[ "${XDG_SESSION_TYPE:-x11}" == wayland ]] && exit 0
command -v "$XRANDR" >/dev/null 2>&1 || exit 0

# AutoBindGPU normally binds the second GPU; repeat so all outputs are visible.
providers="$("$XRANDR" --listproviders 2>/dev/null || true)"
source_ids=()
sink_ids=()
while IFS= read -r line; do
    id="$(awk '{print $4}' <<<"$line")"
    [[ "$id" =~ ^0x[[:xdigit:]]+$ ]] || continue
    [[ "$line" == *"Source Output"* ]] && source_ids+=("$id")
    [[ "$line" == *"Sink Output"* ]] && sink_ids+=("$id")
done <<<"$providers"

if ((${#source_ids[@]} > 0 && ${#sink_ids[@]} > 0)); then
    for id in "${source_ids[@]}"; do
        for candidate in "${sink_ids[@]}"; do
            if [[ "$candidate" != "$id" ]]; then
                log "binding provider $candidate to output source $id"
                "$XRANDR" --setprovideroutputsource "$candidate" "$id" 2>/dev/null \
                    || log "provider bind failed; continuing with available outputs"
                sleep 0.3
                break 2
            fi
        done
    done
fi

mapfile -t outputs < <(connected_outputs)
((${#outputs[@]} > 0)) || exit 0

declare -A output_by_id=()
while IFS=$'\t' read -r out id; do
    [[ -n "$out" && -n "$id" ]] && output_by_id["$id"]="$out"
done < <(edid_ids)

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
if [[ -f "$STATE" ]]; then
    while IFS= read -r want; do
        [[ -n "$want" && "${want:0:1}" != "#" ]] || continue
        out="${output_by_id[$want]:-}"
        if [[ -n "$out" ]] && contains "$out" "${outputs[@]}" && [[ -z "${seen[$out]:-}" ]]; then
            ordered+=("$out")
            seen["$out"]=1
            log "matched $want -> $out"
        fi
    done < "$STATE"
else
    log "no saved order in $STATE (run --setup); using current order"
fi

# Append any connected output not in the saved order (new/unknown monitor).
while IFS= read -r out; do
    [[ -n "$out" && -z "${seen[$out]:-}" ]] || continue
    ordered+=("$out")
    seen["$out"]=1
    log "appending unmatched output $out"
done < <(printf '%s\n' "${outputs[@]}" | sort)

previous=""
for out in "${ordered[@]}"; do
    if [[ -z "$previous" ]]; then
        # --pos takes "XxY" (e.g. 0x0), NOT "0 0".
        log "enabling $out (left) at 0x0"
        "$XRANDR" --output "$out" --auto --primary --pos 0x0 2>/dev/null \
            || log "could not configure $out"
    else
        log "enabling $out right of $previous"
        "$XRANDR" --output "$out" --auto --right-of "$previous" 2>/dev/null \
            || log "could not configure $out"
    fi
    previous="$out"
done
