# The install progress screen: Dolerite's mountain fills as setup progresses, with
# the percentage, a status line and a tip beneath it.
#
# The ISO install dashboard and first-boot setup (dolerite-provision-owner) both
# draw it, so an install that finishes on first boot continues on the screen it
# started on. The ISO vendors this file and its masks out of the runtime package it
# bundles, as it does setup-form.sh, so the two can never draw it differently.
# Each caller keeps its own progress model and hands this the per-mille result.
#
# Sourcing this file only defines functions and state; it never draws.
#
#   progress_icon_layout <tty> <text-width>
#   progress_icon_static                     clear and draw the current fill
#   progress_icon_frame <pm> [status] [tip]  ease toward pm and draw one frame
#   progress_icon_finish                     fill the vein to the top
#
# Frames go to stdout; the caller points that at the console.

PROGRESS_ICON_CSI=$'\033['
PROGRESS_ICON_RESET="${PROGRESS_ICON_CSI}0m"
PROGRESS_ICON_ESCAPE=$'\033''\[[0-9;?]*[A-Za-z]'

# Two mask rows share each terminal cell, using upper and lower half blocks.
ICON_MASK_DIR="${BASH_SOURCE[0]%/*}"
declare -a ICON_MASK=()
ICON_WIDTH=0
ICON_HEIGHT=0
ICON_TOP=1
ICON_LEFT=1
ICON_DRAWN=0
ICON_FRAME=""
ICON_TTY=/dev/tty
ICON_SIZE=""
ICON_COLS=80
ICON_FRAMES=0
ICON_TEXT_WIDTH=78
ICON_TEXT_LIMIT=78
ICON_DISPLAY_PM=0
ICON_TARGET_PM=0

progress_icon_term_size() { stty size 2>/dev/null <"$ICON_TTY" || printf '24 80\n'; }

progress_icon_append_cell() {
  local upper=$1 lower=$2
  if (( upper == 0 && lower == 0 )); then
    ICON_FRAME+="${PROGRESS_ICON_RESET} "
  elif (( upper == lower )); then
    ICON_FRAME+="${PROGRESS_ICON_CSI}${upper};49m█"
  elif (( lower == 0 )); then
    ICON_FRAME+="${PROGRESS_ICON_CSI}${upper};49m▀"
  elif (( upper == 0 )); then
    ICON_FRAME+="${PROGRESS_ICON_CSI}${lower};49m▄"
  else
    ICON_FRAME+="${PROGRESS_ICON_CSI}${lower};$((upper + 10))m▄"
  fi
}

# R = stationary rock,
# V = vein, . = background. Render just the terminal rows the fill crossed.
progress_icon_render() {
  local pm=$1 full=${2:-0} height=${#ICON_MASK[@]}
  local cut=$((height - (pm * height + 500) / 1000))
  local first last row col y upper lower
  local -A colors=([R]=37 [V]=34 [.]=0)
  local -A below=([R]=37 [V]=34 [.]=0)
  if (( full )); then
    first=0 last=$((ICON_HEIGHT - 1))
  elif (( cut < ICON_DRAWN )); then
    first=$((cut / 2)) last=$(((ICON_DRAWN - 1) / 2))
  else
    return 0
  fi
  ICON_FRAME=""
  for ((row=first; row<=last; row++)); do
    y=$((row * 2))
    (( y >= cut )) && colors[V]=32
    (( y + 1 >= cut )) && below[V]=32
    ICON_FRAME+="${PROGRESS_ICON_CSI}$((ICON_TOP + row));${ICON_LEFT}H"
    for ((col=0; col<ICON_WIDTH; col++)); do
      upper=${ICON_MASK[y]:col:1}
      lower=.
      if (( y + 1 < height )); then
        lower=${ICON_MASK[y+1]:col:1}
      fi
      progress_icon_append_cell "${colors[$upper]}" "${below[$lower]}"
    done
  done
  printf '%s%s' "$ICON_FRAME" "$PROGRESS_ICON_RESET"
  ICON_DRAWN=$cut
}

# Center one line of text, escapes included, across the console the layout
# measured. The text is measured in bash, so drawing a line starts no process.
progress_icon_line() {
  local text="$1" plain pad
  printf -v plain '%b' "$text"
  while [[ $plain =~ $PROGRESS_ICON_ESCAPE ]]; do
    plain=${plain/"${BASH_REMATCH[0]}"/}
  done
  pad=$(( (ICON_COLS - ${#plain}) / 2 ))
  (( pad < 0 )) && pad=0
  printf '\r%s2K%*s%b%s\n' "$PROGRESS_ICON_CSI" "$pad" '' "$text" "$PROGRESS_ICON_RESET"
}

# Set the variable <name> to <text>, cut to the text width.
progress_icon_truncate() {
  local text="$2" width="$ICON_TEXT_WIDTH"
  if (( ${#text} > width )); then
    printf -v "$1" '%s…' "${text:0:$((width - 1))}"
  else
    printf -v "$1" '%s' "$text"
  fi
}

# Pick the largest icon the console fits and center it, with the five text rows
# beneath it, vertically. The text never runs wider than <text-width>, which is
# kept apart from the width the current console leaves, so a console that
# shrinks and grows back shows the full text again.
progress_icon_layout() {
  local rows cols top
  ICON_TTY="${1:-/dev/tty}"
  [[ -n ${2:-} ]] && ICON_TEXT_LIMIT=$2
  ICON_SIZE="$(progress_icon_term_size)"
  read -r rows cols <<<"$ICON_SIZE"
  [[ $rows =~ ^[0-9]+$ ]] || rows=24
  [[ $cols =~ ^[0-9]+$ ]] || cols=80
  ICON_COLS=$cols
  # Reserve room for the tip and for its trailing newline on the last row.
  ICON_WIDTH=0 ICON_HEIGHT=0 ICON_MASK=()
  if (( rows >= 27 && cols >= 60 )); then
    ICON_WIDTH=60
  elif (( rows >= 22 && cols >= 45 )); then
    ICON_WIDTH=45
  fi
  if (( ICON_WIDTH )); then
    mapfile -t ICON_MASK <"$ICON_MASK_DIR/rock-$ICON_WIDTH.mask" || return 1
    ICON_HEIGHT=$(( (${#ICON_MASK[@]} + 1) / 2 ))
  fi
  ICON_DRAWN=${#ICON_MASK[@]}
  top=$(( (rows - ICON_HEIGHT - 5) / 2 ))
  (( top < 0 )) && top=0
  ICON_TOP=$((top + 1))
  ICON_LEFT=$(( (cols - ICON_WIDTH) / 2 + 1 ))
  (( ICON_LEFT < 1 )) && ICON_LEFT=1
  ICON_TEXT_WIDTH=$((cols > 2 ? cols - 2 : 1))
  (( ICON_TEXT_WIDTH > ICON_TEXT_LIMIT )) && ICON_TEXT_WIDTH=$ICON_TEXT_LIMIT
  return 0
}

progress_icon_static() {
  progress_icon_layout "$ICON_TTY"
  printf '%s2J%sH' "$PROGRESS_ICON_CSI" "$PROGRESS_ICON_CSI"
  progress_icon_render "$ICON_DISPLAY_PM" 1
}

# Draw one frame toward <pm>, which must never go back. Phase jumps ease over
# several frames, with the percentage following the same position as the fill.
# The status row is blank when no status is given, so the layout never changes
# height. Callers draw ten frames a second while setup works the disk, so a
# frame starts no process except the console size check on every fifth.
progress_icon_frame() {
  local pm="${1:-0}" status="${2:-}" tip="${3:-}" step shown_status="" shown_tip
  [[ $pm =~ ^[0-9]+$ ]] || pm=$ICON_TARGET_PM
  (( pm > 1000 )) && pm=1000
  (( pm < ICON_TARGET_PM )) && pm=$ICON_TARGET_PM
  ICON_TARGET_PM=$pm
  # The framebuffer can settle late in VMs. Rebuild at the new size, preserving
  # progress, instead of leaving the drawing at the old screen coordinates.
  if (( ICON_FRAMES++ % 5 == 0 )); then
    [[ "$(progress_icon_term_size)" == "$ICON_SIZE" ]] || progress_icon_static
  fi
  step=$(( (ICON_TARGET_PM - ICON_DISPLAY_PM + 3) / 4 ))
  ICON_DISPLAY_PM=$((ICON_DISPLAY_PM + step))
  progress_icon_render "$ICON_DISPLAY_PM"

  printf '%s%d;1H' "$PROGRESS_ICON_CSI" "$((ICON_TOP + ICON_HEIGHT + 1))"
  progress_icon_line "${PROGRESS_ICON_CSI}32m$((ICON_DISPLAY_PM / 10))%"
  progress_icon_line ""
  if [[ -n $status ]]; then
    progress_icon_truncate shown_status "$status"
    progress_icon_line "${PROGRESS_ICON_CSI}2m$shown_status"
  else
    progress_icon_line ""
  fi
  progress_icon_truncate shown_tip "$tip"
  progress_icon_line "${PROGRESS_ICON_CSI}2m$shown_tip"
  printf '%sJ' "$PROGRESS_ICON_CSI"
}

# Finish filling the vein. Only a successful run calls this.
progress_icon_finish() {
  local status="${1:-}" tip="${2:-}"
  while (( ICON_DISPLAY_PM < 999 )); do
    progress_icon_frame 1000 "$status" "$tip"
    sleep 0.05
  done
  ICON_DISPLAY_PM=1000
  progress_icon_frame 1000 "$status" "$tip"
}
