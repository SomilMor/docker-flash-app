#!/bin/bash
set -e

APP_NAME="${APP_NAME:-docker-bash-app}"
ENVIRONMENT="${ENV:-dev}"

LOG_FILE="/app/logs/app.log"
mkdir -p /app/logs
touch "$LOG_FILE"
chmod 644 "$LOG_FILE"

exec > >(tee -a "$LOG_FILE") 2>&1 # redirects standard error to stdout and also everything from here to terminal and log files  

log() { # defines a function named log
  local level="$1" #first arg passed to the fn, level = INFO
  shift # shifts remaining args left
  local msg="$*"
  local ts # declare variable for timestamp
  ts="$(date -u +"%Y-%m-%dT%H:%M:%SZ")" # utc timezone
  echo "$ts [$level] [$APP_NAME] $msg" # prints final log line
} 

running=true

shutdown() {
  log INFO "Shutdown signal received. Cleaning up..."
  running=false
}

trap shutdown SIGTERM SIGINT

log INFO "Application starting" # startup marker
log INFO "Environment: $ENVIRONMENT" # mode 
log INFO "Hostname: $(hostname)" # shows the container ID

case "$ENVIRONMENT" in
  dev)
    log INFO "DEV mode enabled"
    df -h
    ;;
  test)
    log INFO "TEST mode enabled"
    ;;
  prod)
    log INFO "PROD mode enabled"
    ;;
  *)
    log WARN "Unknown environment: $ENVIRONMENT"
    ;;
esac

while $running; do
  log INFO "Worker heartbeat"
  sleep 5
done

log INFO "Application exited cleanly"
