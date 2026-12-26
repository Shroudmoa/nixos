#!/usr/bin/env bash
# Lay out the three X outputs before oxwm/GNOME starts.
#
# oxwm 0.12.0 crashes in updateGeom() when RandR changes the root geometry
# while the WM is running, so this must stay in GDM sessionCommands rather than
# in an oxwm autostart/keybinding.
set -uo pipefail

# Physical left-to-right order on pc. Connector names (HDMI-1, DP-1-2, ...)
# are NOT stable across reboots on this two-GPU setup, so match by EDID
# monitor name/serial instead. This is X11/oxwm only; niri/Wayland is separate.
MONITOR_ORDER_EDID=(
    "PL2280H:11171V8800383"  # left
    "PL2480H:11261V6601049"  # middle
    "PL2280H:11171V8B00792"  # right
)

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

# Print "output<TAB>NAME:SERIAL" for each connected output using EDID.
edid_ids() {
    $XRANDR --prop --verbose 2>/dev/null | "${PYTHON3:-python3}" -c '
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

declare -A output_by_id=()
while IFS=$'\t' read -r out id; do
    [[ -n "$out" && -n "$id" ]] || continue
    output_by_id["$id"]="$out"
done < <(edid_ids)

declare -A seen=()
ordered=()
for want in "${MONITOR_ORDER_EDID[@]}"; do
    out="${output_by_id[$want]:-}"
    if [[ -n "$out" ]] && contains "$out" "${outputs[@]}" && [[ -z "${seen[$out]:-}" ]]; then
        ordered+=("$out")
        seen["$out"]=1
        log "matched $want -> $out"
    fi
done

# Append any connected output not matched by EDID (new/unknown monitor).
while IFS= read -r output; do
    [[ -n "$output" && -z "${seen[$output]:-}" ]] || continue
    ordered+=("$output")
    seen["$output"]=1
    log "appending unmatched output $output"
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
