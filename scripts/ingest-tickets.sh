#!/usr/bin/env bash
# ingest-tickets.sh — Load new tickets from inbox/ into a processing queue
# Marks tickets as seen and outputs a manifest for downstream agents.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BASE_DIR="$(dirname "$SCRIPT_DIR")"
INBOX_DIR="$BASE_DIR/inbox"
QUEUE_DIR="$BASE_DIR/queue"
CLASSIFIED_DIR="$BASE_DIR/classified"

mkdir -p "$QUEUE_DIR"

echo "=== Support Ticket Ingestion ==="
echo "Timestamp: $(date -u +"%Y-%m-%dT%H:%M:%SZ")"
echo ""

# Find all ticket files in inbox
TICKET_COUNT=0
NEW_COUNT=0
SKIPPED_COUNT=0

declare -a NEW_TICKETS=()

for ticket_file in "$INBOX_DIR"/ticket-*.md; do
  [ -f "$ticket_file" ] || continue
  TICKET_COUNT=$((TICKET_COUNT + 1))

  ticket_name="$(basename "$ticket_file" .md)"

  # Check if already classified
  if [ -f "$CLASSIFIED_DIR/${ticket_name}.json" ]; then
    echo "SKIP: $ticket_name (already classified)"
    SKIPPED_COUNT=$((SKIPPED_COUNT + 1))
    continue
  fi

  # Check if already in queue
  if [ -f "$QUEUE_DIR/${ticket_name}.queued" ]; then
    echo "SKIP: $ticket_name (already in queue)"
    SKIPPED_COUNT=$((SKIPPED_COUNT + 1))
    continue
  fi

  # Mark as queued
  touch "$QUEUE_DIR/${ticket_name}.queued"
  NEW_TICKETS+=("$ticket_name")
  NEW_COUNT=$((NEW_COUNT + 1))
  echo "QUEUED: $ticket_name"
done

echo ""
echo "=== Ingestion Summary ==="
echo "Total tickets in inbox: $TICKET_COUNT"
echo "New tickets queued:     $NEW_COUNT"
echo "Skipped (already seen): $SKIPPED_COUNT"
echo ""

# Write manifest for downstream agents
MANIFEST_FILE="$QUEUE_DIR/manifest.json"
{
  echo "{"
  echo "  \"ingested_at\": \"$(date -u +"%Y-%m-%dT%H:%M:%SZ")\","
  echo "  \"total_in_inbox\": $TICKET_COUNT,"
  echo "  \"new_tickets\": $NEW_COUNT,"
  echo "  \"skipped\": $SKIPPED_COUNT,"
  echo "  \"queued\": ["
  FIRST=true
  for t in "${NEW_TICKETS[@]+"${NEW_TICKETS[@]}"}"; do
    if [ "$FIRST" = true ]; then
      FIRST=false
    else
      echo "    ,"
    fi
    echo "    \"$t\""
  done
  echo "  ]"
  echo "}"
} > "$MANIFEST_FILE"

echo "Manifest written to: $MANIFEST_FILE"

if [ "$NEW_COUNT" -eq 0 ]; then
  echo ""
  echo "No new tickets to process. Pipeline will proceed with existing classified tickets."
fi

exit 0
