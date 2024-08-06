#!/bin/bash
# Fonction log
log() {
  local message="$1"
  local script_name=$(basename "${BASH_SOURCE[1]}")
  local timestamp=$(date +"%Y-%m-%d %H:%M:%S")
  if [[ "$MODE" == "service" ]]; then
    echo "[$timestamp] [$script_name] $message" | logger -t watchDir.service
  elif [[ "$MODE" == "debug" ]]; then
    echo "[$timestamp] [$script_name] $message" >> /tmp/watchDir.log 2>&1
  else
    echo "[$timestamp] [$script_name] $message" >&2
  fi
}
