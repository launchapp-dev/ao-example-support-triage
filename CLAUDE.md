# Support Triage — Project Context

This is an AO example project demonstrating an AI-powered customer support triage pipeline.

## What This Project Does

Automates the high-volume, repetitive work of support ticket management:
- Classifies incoming tickets by category, priority, and team
- Routes to the right team automatically
- Drafts context-aware response suggestions for human review
- Escalates SLA breaches and deteriorating situations
- Analyzes resolved tickets to improve the knowledge base
- Generates analytics dashboards

## Directory Structure

```
inbox/          — Incoming ticket files (*.md). Drop new tickets here.
classified/     — Classification JSON files written by ticket-classifier
                  index.json is the master list of all classified tickets
drafts/         — Response draft files written by response-drafter
escalations/    — Assessment JSONs and escalation briefs
reports/        — Analytics dashboards (dashboard.json, dashboard.md)
                  and KB gap analysis
knowledge-base/ — KB articles used by response-drafter for context
config/         — Routing rules, SLA thresholds, escalation policies
scripts/        — Bash scripts for ticket ingestion and dashboard generation
queue/          — Internal queue state (managed by ingest-tickets.sh)
```

## Adding New Tickets

To add real tickets to the demo:
1. Create a new `.md` file in `inbox/` following the format in existing ticket files
2. Run the `full-triage` workflow or let the scheduled `ticket-monitoring` pick it up

## Connecting to Real Ticketing Systems

This demo uses markdown files as the ticket store. To connect to a real system:
- **Zendesk**: Replace `ingest-tickets.sh` with a Zendesk API call
- **Intercom**: Use the Intercom API to pull new conversations
- **Linear**: Pull support issues from a designated Linear team
- **Email**: Parse inbound email via a mail webhook (Postmark, SendGrid Inbound)

Update the filesystem MCP path in `.ao/workflows/mcp-servers.yaml` to point to your deployment directory.

## Agent Models

- **ticket-classifier** and **metrics-reporter**: Haiku — fast and cheap for high-volume work
- **response-drafter**, **escalation-manager**, **kb-analyst**: Sonnet — analytical writing tasks
- **support-strategist**: Opus — reserved for the highest-stakes escalation decisions

## Configuration Files

- `config/routing-rules.yaml` — Edit to match your org's category/team structure
- `config/sla-thresholds.yaml` — Adjust SLA targets to match your service commitments
- `config/escalation-policies.yaml` — Define your escalation levels and goodwill policies

## Schedules

- Every 15 minutes: `ticket-monitoring` workflow (ingest, classify, check SLA, dashboard)
- Every Monday 9 AM: `kb-review` workflow (gap analysis + dashboard)

Both schedules can be disabled in `.ao/workflows/schedules.yaml`.
