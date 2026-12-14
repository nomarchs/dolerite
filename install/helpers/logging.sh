dolerite_log_to_stdout() {
  [[ ${DOLERITE_LOG_TO_STDOUT:-} == "1" || -z ${DOLERITE_INSTALL_LOG_FILE:-} ]]
}

dolerite_log_line() {
  if dolerite_log_to_stdout; then
    echo "$1"
  else
    echo "$1" >>"$DOLERITE_INSTALL_LOG_FILE"
  fi
}

start_install_log() {
  if ! dolerite_log_to_stdout; then
    mkdir -p "$(dirname "$DOLERITE_INSTALL_LOG_FILE")"
    touch "$DOLERITE_INSTALL_LOG_FILE"
    chmod 666 "$DOLERITE_INSTALL_LOG_FILE" 2>/dev/null || true
  fi

  export DOLERITE_START_TIME="${DOLERITE_START_TIME:-$(date '+%Y-%m-%d %H:%M:%S')}"
  export DOLERITE_START_EPOCH="${DOLERITE_START_EPOCH:-$(date +%s)}"

  dolerite_log_line "=== Dolerite Setup Started: $DOLERITE_START_TIME ==="
}

stop_install_log() {
  local end_time end_epoch duration mins secs
  end_time=$(date '+%Y-%m-%d %H:%M:%S')
  end_epoch=$(date +%s)

  dolerite_log_line "=== Dolerite Setup Completed: $end_time ==="

  if [[ -n ${DOLERITE_START_EPOCH:-} ]]; then
    duration=$((end_epoch - DOLERITE_START_EPOCH))
    mins=$((duration / 60))
    secs=$((duration % 60))
    dolerite_log_line "Dolerite setup: ${mins}m ${secs}s"
  fi
}

run_logged() {
  local script="$1"
  local exit_code errexit_was_set=0

  dolerite_log_line "[$(date '+%Y-%m-%d %H:%M:%S')] Starting: $script"

  case $- in
    *e*)
      errexit_was_set=1
      set +e
      ;;
  esac

  local runner=(bash -eE)
  if [[ ${DOLERITE_INSTALL_DEBUG:-} == "1" ]]; then
    runner=(bash -x -eE)
  fi

  if dolerite_log_to_stdout; then
    PS4='+ ${BASH_SOURCE[0]##*/}:${LINENO}:${FUNCNAME[0]:-main}: ' \
      "${runner[@]}" -c 'source "$1"' bash "$script" </dev/null 2>&1
  else
    PS4='+ ${BASH_SOURCE[0]##*/}:${LINENO}:${FUNCNAME[0]:-main}: ' \
      "${runner[@]}" -c 'source "$1"' bash "$script" </dev/null >>"$DOLERITE_INSTALL_LOG_FILE" 2>&1
  fi

  exit_code=$?
  (( errexit_was_set )) && set -e

  if (( exit_code == 0 )); then
    dolerite_log_line "[$(date '+%Y-%m-%d %H:%M:%S')] Completed: $script"
  else
    dolerite_log_line "[$(date '+%Y-%m-%d %H:%M:%S')] Failed: $script (exit code: $exit_code)"
  fi

  return $exit_code
}
