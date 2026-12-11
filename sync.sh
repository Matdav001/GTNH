#!/usr/bin/env bash
set -euo pipefail

BACKUP_DIR="/game/GTNH/mc-data/backups"
REMOTE="GTNH:/GTNH/Server"
STATE_FILE="/game/GTNH/.last_backup_state"
LOCK_FILE="/tmp/gtnh-backup-sync.lock"

# Prevent overlapping runs
exec 9>"$LOCK_FILE"
flock -n 9 || exit 0

# Don't sync if backup directory doesn't exist or has no backup files yet
if [ ! -d "$BACKUP_DIR" ] || [ -z "$(find "$BACKUP_DIR" -maxdepth 1 -type f -name '*.zip' -print -quit)" ]; then
  exit 0
fi

# Fingerprint backup files by name, size, and mtime (avoids hashing multi-GB zips)
CURRENT_STATE=$(find "$BACKUP_DIR" -maxdepth 1 -type f -name '*.zip' -printf '%f %s %T@\n' | sort | sha256sum | awk '{print $1}')

if [ -f "$STATE_FILE" ] && [ "$(cat "$STATE_FILE")" = "$CURRENT_STATE" ]; then
  exit 0
fi

rclone dedupe --dedupe-mode newest "$REMOTE"
rclone sync --delete-before --ignore-existing "$BACKUP_DIR/" "$REMOTE"
rclone cleanup "${REMOTE%%:*}:"

# Only record state after a successful sync so failures retry next run
echo "$CURRENT_STATE" > "$STATE_FILE"
