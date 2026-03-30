# Support Triage

AI-powered customer support pipeline — classifies tickets, routes to the right team, drafts responses, escalates SLA breaches, and generates analytics dashboards.

## Workflow

```
                    ┌─────────────────────────────────────────────────────┐
                    │                  full-triage                         │
                    └─────────────────────────────────────────────────────┘

  ┌───────────────┐   ┌───────────────┐   ┌────────────────────────────────┐
  │ ingest-tickets│──▶│classify-tickets│──▶│       triage-review            │
  │   (command)   │   │    (Haiku)     │   │        (Opus)                  │
  └───────────────┘   └───────────────┘   └────────────────────────────────┘
                                                  │          │          │
                                               approve    override   escalate
                                                  │          │          │
                                                  │          ▼          │
                                                  │  classify-tickets   │
                                                  │  (rework, max 2x)   │
                                                  │                     │
                                                  ▼                     ▼
                                        ┌──────────────────┐   ┌──────────────────┐
                                        │  draft-responses  │   │escalation-handling│
                                        │    (Sonnet)       │   │     (Opus)        │
                                        └──────────────────┘   └──────────────────┘
                                                  │                     │
                                                  ▼                     │
                                        ┌──────────────────┐            │
                                        │  response-review  │            │
                                        │  (manual gate)    │            │
                                        └──────────────────┘            │
                                                  │                     │
                                                  ▼                     │
                                        ┌──────────────────┐            │
                                        │ check-escalations│            │
                                        │    (Sonnet)       │            │
                                        └──────────────────┘            │
                                           │        │                   │
                                        escalate  monitor/resolved      │
                                           │        │                   │
                                           ▼        ▼                   │
                                   ┌──────────────────┐ ◀───────────────┘
                                   │escalation-handling│
                                   │     (Opus)        │
                                   └──────────────────┘
                                           │
                                           ▼
                                   ┌──────────────────┐   ┌──────────────────┐
                                   │   analyze-gaps    │──▶│generate-dashboard│
                                   │    (Sonnet)       │   │   (command)      │
                                   └──────────────────┘   └──────────────────┘
```

## Quick Start

```bash
cd examples/support-triage
ao daemon start

# Run the full pipeline on sample tickets
ao workflow run full-triage

# Or start the continuous monitoring schedule
ao daemon start --autonomous
```

## Agents

| Agent | Model | Role |
|---|---|---|
| **ticket-classifier** | claude-haiku-4-5 | Fast bulk classification — category, priority, team routing |
| **response-drafter** | claude-sonnet-4-6 | Context-aware response drafts using KB articles |
| **escalation-manager** | claude-sonnet-4-6 | SLA monitoring, sentiment analysis, escalation decisions |
| **kb-analyst** | claude-sonnet-4-6 | Identifies KB gaps and stale articles from resolved tickets |
| **support-strategist** | claude-opus-4-6 | Senior escalation handling, triage overrides, KB strategy |
| **metrics-reporter** | claude-haiku-4-5 | Analytics dashboards — category/priority/SLA breakdowns |

## Classification System

Every ticket is assigned:

| Field | Options |
|---|---|
| **Category** | `bug` · `billing` · `feature-request` · `account` · `general` |
| **Priority** | `critical` · `high` · `medium` · `low` |
| **Team** | `engineering` · `billing` · `product` · `general-support` |
| **Sentiment** | `frustrated` · `neutral` · `positive` |

Priority guidelines: `critical` = service down or data loss · `high` = core feature broken · `medium` = non-critical, workaround available · `low` = cosmetic or question.

## Decision Contracts

### triage-review (Opus strategist reviews critical/high tickets)

```
verdict: approve    → proceed to draft-responses
verdict: override   → send back to classify-tickets with correction (max 2x)
verdict: escalate   → jump directly to escalation-handling
```

### check-escalations (Sonnet scans all open tickets for SLA breaches)

```
verdict: escalate   → trigger escalation-handling phase
verdict: monitor    → continue to analyze-gaps
verdict: resolved   → continue to analyze-gaps
```

## Manual Gates

**response-review** — The pipeline pauses here. Human support agents:
1. Review all drafts in `drafts/`
2. Edit as needed (AI drafts are starting points)
3. Send approved responses to customers
4. Approve the gate to continue

This ensures no AI-generated response ever reaches a customer without human review.

## Scheduled Workflows

| Schedule | Cron | Workflow | Purpose |
|---|---|---|---|
| `continuous-monitor` | `*/15 * * * *` | `ticket-monitoring` | Ingest → classify → SLA check → dashboard |
| `weekly-kb-review` | `0 9 * * 1` | `kb-review` | Monday gap analysis + dashboard |

## Configuration

| File | Purpose |
|---|---|
| `config/routing-rules.yaml` | Category definitions, team routing rules |
| `config/sla-thresholds.yaml` | Response time targets by priority |
| `config/escalation-policies.yaml` | Escalation levels, goodwill gesture guidelines |

## AO Features Demonstrated

1. **Decision contracts** — structured approve/override/escalate verdicts with required reasoning fields
2. **Manual approval gates** — `response-review` pauses the pipeline for human sign-off
3. **Rework loops** — triage-review can override classification and send back (max 2 attempts)
4. **Phase routing** — escalation path bypasses drafting; escalation check can trigger handling
5. **Scheduled workflows** — two schedules for different operational cadences
6. **Multi-model routing** — Haiku for bulk work, Sonnet for analysis, Opus for decisions
7. **Command phases** — bash scripts for ticket ingestion and dashboard generation
8. **Multiple workflows** — `full-triage`, `ticket-monitoring`, `kb-review` serve different needs

## Sample Data

7 realistic sample tickets covering all categories and priorities:

| Ticket | Category | Priority | Issue |
|---|---|---|---|
| ticket-001 | bug | critical | Data corruption after maintenance (enterprise) |
| ticket-002 | billing | medium | Duplicate charge on pro plan |
| ticket-003 | account | high | SSO redirect loop blocking 12 users |
| ticket-004 | feature-request | low | Dark mode request |
| ticket-005 | bug | high | API rate limits not updated after plan upgrade |
| ticket-006 | general | low | How to invite team members |
| ticket-007 | bug | medium | App extremely slow from Sydney |

## Requirements

No external API keys required — this example runs entirely on local files.

- `ao` CLI with daemon support
- Node.js (for MCP servers via npx)
- `@modelcontextprotocol/server-filesystem` (installed automatically via npx)
- `@modelcontextprotocol/server-sequential-thinking` (installed automatically via npx)

## Extending This Example

**Connect to a real ticketing system:**
Replace `scripts/ingest-tickets.sh` with an API call to Zendesk, Intercom, Linear, or Freshdesk. Return tickets in the same markdown format used by inbox/ files.

**Add Slack notifications for escalations:**
Add a `gh-cli-mcp` or custom Slack MCP server to the escalation-handling phase to ping a Slack channel when escalation briefs are written.

**Integrate with a CRM:**
Add Salesforce or HubSpot MCP to the response-drafter to pull customer account history and personalize responses.
