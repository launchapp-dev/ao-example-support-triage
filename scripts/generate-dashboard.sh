#!/usr/bin/env bash
# generate-dashboard.sh — Compile support metrics into analytics dashboard
# Reads from classified/, drafts/, escalations/ and writes to reports/

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BASE_DIR="$(dirname "$SCRIPT_DIR")"
CLASSIFIED_DIR="$BASE_DIR/classified"
DRAFTS_DIR="$BASE_DIR/drafts"
ESCALATIONS_DIR="$BASE_DIR/escalations"
REPORTS_DIR="$BASE_DIR/reports"

mkdir -p "$REPORTS_DIR"

TIMESTAMP="$(date -u +"%Y-%m-%dT%H:%M:%SZ")"

echo "=== Support Dashboard Generator ==="
echo "Timestamp: $TIMESTAMP"
echo ""

# Count tickets by reading classified JSON files
TOTAL=0
BUG=0; BILLING=0; FEATURE=0; ACCOUNT=0; GENERAL=0
CRITICAL=0; HIGH=0; MEDIUM=0; LOW=0
ENG=0; BILL_TEAM=0; PRODUCT=0; GEN_SUPPORT=0
FRUSTRATED=0; NEUTRAL=0; POSITIVE=0
TOTAL_HOURS=0

for f in "$CLASSIFIED_DIR"/ticket-*.json; do
  [ -f "$f" ] || continue
  TOTAL=$((TOTAL + 1))

  # Extract fields using grep + sed (no jq dependency)
  category=$(grep '"category"' "$f" | sed 's/.*: *"\([^"]*\)".*/\1/')
  priority=$(grep '"priority"' "$f" | sed 's/.*: *"\([^"]*\)".*/\1/')
  team=$(grep '"team"' "$f" | sed 's/.*: *"\([^"]*\)".*/\1/')
  sentiment=$(grep '"sentiment"' "$f" | sed 's/.*: *"\([^"]*\)".*/\1/')
  hours=$(grep '"estimated_resolution_hours"' "$f" | sed 's/[^0-9.]//g')

  case "$category" in
    bug) BUG=$((BUG + 1)) ;;
    billing) BILLING=$((BILLING + 1)) ;;
    feature-request) FEATURE=$((FEATURE + 1)) ;;
    account) ACCOUNT=$((ACCOUNT + 1)) ;;
    general) GENERAL=$((GENERAL + 1)) ;;
  esac

  case "$priority" in
    critical) CRITICAL=$((CRITICAL + 1)) ;;
    high) HIGH=$((HIGH + 1)) ;;
    medium) MEDIUM=$((MEDIUM + 1)) ;;
    low) LOW=$((LOW + 1)) ;;
  esac

  case "$team" in
    engineering) ENG=$((ENG + 1)) ;;
    billing) BILL_TEAM=$((BILL_TEAM + 1)) ;;
    product) PRODUCT=$((PRODUCT + 1)) ;;
    general-support) GEN_SUPPORT=$((GEN_SUPPORT + 1)) ;;
  esac

  case "$sentiment" in
    frustrated) FRUSTRATED=$((FRUSTRATED + 1)) ;;
    neutral) NEUTRAL=$((NEUTRAL + 1)) ;;
    positive) POSITIVE=$((POSITIVE + 1)) ;;
  esac

  if [ -n "$hours" ] && [ "$hours" != "" ]; then
    TOTAL_HOURS=$(echo "$TOTAL_HOURS + ${hours:-0}" | bc 2>/dev/null || echo "$TOTAL_HOURS")
  fi
done

# Count drafts
DRAFTS_COUNT=$(ls "$DRAFTS_DIR"/ticket-*.md 2>/dev/null | wc -l | tr -d ' ')

# Count escalations
ESCALATIONS_COUNT=$(ls "$ESCALATIONS_DIR"/ticket-*-brief.md 2>/dev/null | wc -l | tr -d ' ')

# Calculate escalation rate
if [ "$TOTAL" -gt 0 ]; then
  ESC_RATE=$(echo "scale=2; $ESCALATIONS_COUNT / $TOTAL" | bc 2>/dev/null || echo "0.00")
  AVG_HOURS=$(echo "scale=1; $TOTAL_HOURS / $TOTAL" | bc 2>/dev/null || echo "0.0")
else
  ESC_RATE="0.00"
  AVG_HOURS="0.0"
fi

# Write JSON dashboard
cat > "$REPORTS_DIR/dashboard.json" << EOF
{
  "generated_at": "$TIMESTAMP",
  "period": "current queue snapshot",
  "total_tickets": $TOTAL,
  "by_category": {
    "bug": $BUG,
    "billing": $BILLING,
    "feature-request": $FEATURE,
    "account": $ACCOUNT,
    "general": $GENERAL
  },
  "by_priority": {
    "critical": $CRITICAL,
    "high": $HIGH,
    "medium": $MEDIUM,
    "low": $LOW
  },
  "by_team": {
    "engineering": $ENG,
    "billing": $BILL_TEAM,
    "product": $PRODUCT,
    "general-support": $GEN_SUPPORT
  },
  "pipeline_progress": {
    "classified": $TOTAL,
    "response_drafted": $DRAFTS_COUNT,
    "escalated": $ESCALATIONS_COUNT
  },
  "escalation_rate": $ESC_RATE,
  "avg_estimated_resolution_hours": $AVG_HOURS,
  "sentiment_breakdown": {
    "frustrated": $FRUSTRATED,
    "neutral": $NEUTRAL,
    "positive": $POSITIVE
  }
}
EOF

echo "Dashboard JSON written to: $REPORTS_DIR/dashboard.json"

# Write Markdown dashboard
cat > "$REPORTS_DIR/dashboard.md" << EOF
# Support Dashboard
**Generated:** $TIMESTAMP

## Summary

| Metric | Count |
|---|---|
| Total Tickets | $TOTAL |
| Response Drafts Ready | $DRAFTS_COUNT |
| Escalations | $ESCALATIONS_COUNT |
| Escalation Rate | ${ESC_RATE} |
| Avg Estimated Resolution | ${AVG_HOURS}h |

## Ticket Volume by Category

| Category | Count | % of Total |
|---|---|---|
| Bug | $BUG | $([ "$TOTAL" -gt 0 ] && echo "scale=0; $BUG * 100 / $TOTAL" | bc)% |
| Billing | $BILLING | $([ "$TOTAL" -gt 0 ] && echo "scale=0; $BILLING * 100 / $TOTAL" | bc)% |
| Feature Request | $FEATURE | $([ "$TOTAL" -gt 0 ] && echo "scale=0; $FEATURE * 100 / $TOTAL" | bc)% |
| Account | $ACCOUNT | $([ "$TOTAL" -gt 0 ] && echo "scale=0; $ACCOUNT * 100 / $TOTAL" | bc)% |
| General | $GENERAL | $([ "$TOTAL" -gt 0 ] && echo "scale=0; $GENERAL * 100 / $TOTAL" | bc)% |

## Priority Distribution

| Priority | Count | SLA Target |
|---|---|---|
| Critical | $CRITICAL | 1h first response |
| High | $HIGH | 4h first response |
| Medium | $MEDIUM | 24h first response |
| Low | $LOW | 48h first response |

## Team Workload

| Team | Tickets Assigned |
|---|---|
| Engineering | $ENG |
| Billing | $BILL_TEAM |
| Product | $PRODUCT |
| General Support | $GEN_SUPPORT |

## Customer Sentiment

| Sentiment | Count |
|---|---|
| Frustrated | $FRUSTRATED |
| Neutral | $NEUTRAL |
| Positive | $POSITIVE |

## Pipeline Progress

- **Classified:** $TOTAL tickets processed through ticket-classifier
- **Drafts Ready:** $DRAFTS_COUNT response drafts written and awaiting human review
- **Escalated:** $ESCALATIONS_COUNT tickets escalated with escalation briefs

---
*Generated by support-triage pipeline · ao-examples*
EOF

echo "Dashboard Markdown written to: $REPORTS_DIR/dashboard.md"
echo ""
echo "=== Dashboard complete ==="

exit 0
