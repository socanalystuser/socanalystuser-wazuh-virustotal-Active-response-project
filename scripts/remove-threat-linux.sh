#!/bin/bash
#
# remove-threat-linux.sh
# Wazuh Active Response script — quarantines a file confirmed malicious
# by the VirusTotal integration, rather than deleting it outright.
#
# Deploy to: /var/ossec/active-response/bin/remove-threat-linux.sh
# Must be owned by root and executable (chmod 750).
#
# Wazuh active-response scripts receive a JSON payload on stdin
# describing the triggering alert, including the affected file path.

QUARANTINE_DIR="/var/ossec/quarantine"
LOG_FILE="/var/ossec/logs/active-responses.log"

mkdir -p "$QUARANTINE_DIR"
chmod 700 "$QUARANTINE_DIR"

# Read the JSON input Wazuh passes to the script
read INPUT_JSON

# Extract the affected file path from the alert payload.
# (Field name depends on your rule's decoded output — adjust as needed
#  to match how your VirusTotal rule surfaces the file path.)
FILE_PATH=$(echo "$INPUT_JSON" | grep -o '"syscheck.path":"[^"]*"' | cut -d':' -f2- | tr -d '"')

TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')

if [ -z "$FILE_PATH" ]; then
  echo "$TIMESTAMP - ERROR - Could not extract file path from alert payload" >> "$LOG_FILE"
  exit 1
fi

if [ -f "$FILE_PATH" ]; then
  FILE_HASH=$(sha256sum "$FILE_PATH" | awk '{print $1}')
  QUARANTINE_NAME="$(basename "$FILE_PATH")_$(date +%s)"

  mv "$FILE_PATH" "$QUARANTINE_DIR/$QUARANTINE_NAME"
  chmod 000 "$QUARANTINE_DIR/$QUARANTINE_NAME"

  echo "$TIMESTAMP - QUARANTINED - Original: $FILE_PATH | SHA256: $FILE_HASH | Quarantine: $QUARANTINE_DIR/$QUARANTINE_NAME" >> "$LOG_FILE"
else
  echo "$TIMESTAMP - SKIPPED - File no longer exists: $FILE_PATH" >> "$LOG_FILE"
fi

exit 0
