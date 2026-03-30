# Support Triage — Example Plan

## Overview

A customer support ticket triage and resolution pipeline that classifies incoming tickets, prioritizes by urgency and business impact, routes to the appropriate team, drafts response suggestions, escalates stale tickets, and produces support analytics dashboards identifying knowledge base gaps.

This example showcases AO as a **customer operations automation system** — agents handle the high-volume, repetitive work of ticket classification, routing, and draft responses while humans retain control over complex escalations and final customer-facing communication.

---

## Agents

| Agent | Model | Role |
|---|---|---|
| **ticket-classifier** | `claude-haiku-4-5` | Fast bulk classification — reads ticket content, assigns category, priority, and team routing |
| **response-drafter** | `claude-sonnet-4-6` | Drafts context-aware response suggestions by referencing the knowledge base and ticket history |
| **escalation-manager** | `claude-sonnet-4-6` | Monitors ticket age and sentiment, decides when to escalate stale or deteriorating tickets |
| **kb-analyst** | `claude-sonnet-4-6` | Analyzes resolved tickets to identify knowledge base gaps, proposes new KB articles |
| **support-strategist** | `claude-opus-4-6` | Senior decision-maker — reviews complex/escalated tickets, overrides routing, approves KB changes |
| **metrics-reporter** | `claude-haiku-4-5` | Generates support analytics dashboards — resolution times, category breakdowns, SLA compliance |

**Models used:** 3 different models — Haiku for high-volume commodity work (classification, metrics), Sonnet for analytical tasks (response drafting, escalation logic, KB analysis), Opus for the highest-stakes decisions (complex escalations, KB strategy).

---

## Phase Pipeline

```
1. ingest-tickets          (command)   — Run ticket ingestion script to load new tickets from inbox/
                                         Output: tickets staged in queue/ with metadata
2. classify-tickets        (agent)     — ticket-classifier reads each ticket, assigns:
                                         - category (bug, billing, feature-request, account, general)
                                         - priority (critical, high, medium, low)
                                         - team (engineering, billing, product, general-support)
                                         Output: classified tickets in classified/ with structured JSON
3. triage-review           (agent)     — support-strategist reviews critical/high tickets
                                         Decision contract: { verdict: approve|override|escalate, reasoning }
   on_verdict:
     override → classify-tickets (re-classify with strategist feedback)
     escalate → escalation-handling (immediate escalation path)
     approve  → draft-responses (advance)
4. draft-responses         (agent)     — response-drafter generates suggested replies per ticket
                                         References: knowledge-base/, ticket history, classification
                                         Output: response drafts in drafts/
5. response-review         (manual)    — Human support agents review drafts, send to customers
6. check-escalations       (agent)     — escalation-manager scans all open tickets for:
                                         - SLA breaches (time-based)
                                         - Negative sentiment trends
                                         - Repeat contacts from same customer
                                         Decision contract: { verdict: escalate|monitor|resolved, reasoning }
   on_verdict:
     escalate → escalation-handling
     monitor  → analyze-gaps (continue to analytics)
     resolved → analyze-gaps
7. escalation-handling     (agent)     — support-strategist handles escalated tickets
                                         Produces escalation briefs with recommended actions
                                         Output: escalation reports in escalations/
8. analyze-gaps            (agent)     — kb-analyst reviews resolved tickets to find:
                                         - Recurring questions without KB articles
                                         - Outdated KB articles
                                         - Missing troubleshooting guides
                                         Output: gap-analysis report in reports/
9. generate-dashboard      (command)   — Compile support metrics into analytics dashboard
                                         Input: all classified, resolved, escalated tickets
                                         Output: reports/dashboard.json and reports/dashboard.md
```

### Key Routing

- **Triage review loop** — support-strategist can override classification (max 2 rework attempts), sending tickets back for re-classification with corrective feedback
- **Escalation path** — critical tickets can be escalated directly from triage review, bypassing response drafting
- **Escalation check** — after responses are drafted/reviewed, the escalation manager checks for SLA breaches and sentiment issues
- **Manual gate** — humans review and send all customer-facing responses (response-review)
- **Analytics always runs** — gap analysis and dashboard generation happen regardless of escalation outcomes

---

## Workflows

### `full-triage` (default)
Complete pipeline: ingest → classify → triage review → draft responses → human review → escalation check → escalation handling → gap analysis → dashboard

### `ticket-monitoring`
Subset for scheduled runs: ingest-tickets → classify-tickets → check-escalations → generate-dashboard
Used for continuous monitoring of new tickets and SLA compliance without full response drafting.

### `kb-review`
Subset for periodic knowledge base maintenance: analyze-gaps → generate-dashboard
Used weekly to identify knowledge base improvements from recently resolved tickets.

---

## Schedule

```yaml
continuous-monitor:
  cron: "*/15 * * * *"        # Every 15 minutes
  workflow_ref: ticket-monitoring
  description: "Continuous ticket intake, classification, and SLA monitoring"

weekly-kb-review:
  cron: "0 9 * * 1"           # 9 AM Monday
  workflow_ref: kb-review
  description: "Weekly knowledge base gap analysis from resolved tickets"
```

---

## MCP Servers

- **filesystem** — read/write tickets, drafts, knowledge base articles, reports
- **sequential-thinking** — used by support-strategist for structured reasoning through complex escalations and by kb-analyst for gap analysis

---

## Supporting Files

```
examples/support-triage/
├── .ao/workflows/
│   ├── agents.yaml
│   ├── phases.yaml
│   ├── workflows.yaml
│   ├── schedules.yaml
│   └── mcp-servers.yaml
├── config/
│   ├── routing-rules.yaml         # Team routing rules, category definitions
│   ├── sla-thresholds.yaml        # SLA times by priority level
│   └── escalation-policies.yaml   # When and how to escalate
├── knowledge-base/
│   ├── billing-faq.md             # Sample KB article — billing questions
│   ├── account-setup.md           # Sample KB article — account setup
│   └── common-bugs.md             # Sample KB article — known issues
├── inbox/                         # Incoming tickets (sample data)
│   ├── ticket-001.md
│   ├── ticket-002.md
│   ├── ticket-003.md
│   ├── ticket-004.md
│   ├── ticket-005.md
│   ├── ticket-006.md
│   └── ticket-007.md
├── classified/                    # Classified tickets with metadata
├── drafts/                        # Response drafts per ticket
├── escalations/                   # Escalation briefs
├── reports/                       # Analytics dashboards and gap analyses
├── scripts/
│   ├── ingest-tickets.sh          # Load tickets from inbox/ into queue/
│   └── generate-dashboard.sh      # Compile metrics into dashboard
├── PLAN.md
├── CLAUDE.md
└── README.md
```

---

## AO Features Demonstrated

1. **Decision contracts** — structured priority/routing verdicts and escalation decisions with required reasoning
2. **Manual approval gates** — humans review and send all customer-facing responses
3. **Phase routing with rework loops** — triage review can override classification, escalation check can trigger escalation handling
4. **Scheduled workflows** — 15-minute ticket monitoring cycle, weekly KB review
5. **Multi-model routing** — Haiku for bulk classification, Sonnet for analytical response drafting, Opus for complex escalation decisions
6. **Command phases** — ticket ingestion and dashboard generation scripts
7. **Multiple workflows** — full-triage, ticket-monitoring, kb-review for different operational cadences
8. **Output contracts** — structured ticket classifications, response drafts, escalation briefs, analytics dashboards

---

## Design Decisions

- **No real ticketing integration** — this is a demo. Tickets are markdown files in `inbox/`. The README notes where you'd plug in Zendesk, Intercom, Freshdesk, or Linear APIs.
- **Manual response review** — all customer-facing responses require human approval. The `response-review` phase is manual — it pauses the pipeline and waits for support agents to review and send drafts.
- **Opus for escalation strategy only** — expensive model reserved for complex escalation decisions and KB strategy. Haiku handles commodity classification and metrics.
- **15-minute monitoring cycle** — frequent enough to catch SLA breaches quickly without excessive resource use. Adjustable in schedules.yaml.
- **Sample data included** — 7 realistic sample tickets spanning all categories (bug, billing, feature request, account issue, general) and priorities so the pipeline runs out of the box.
- **Knowledge base is referenced, not generated** — the response drafter uses existing KB articles as context. The kb-analyst identifies gaps but doesn't auto-generate articles (that would need human review).
- **SLA thresholds are configurable** — response time targets per priority level are in `config/sla-thresholds.yaml`, not hardcoded in agent prompts.
- **Routing rules are configurable** — category-to-team mappings are in `config/routing-rules.yaml`, making it easy to adapt to any org's support structure.

---

## README Outline

1. One-liner: "AI-powered support ticket triage with classification, response drafting, escalation management, and analytics"
2. Workflow diagram (ASCII showing the phase flow with decision branches and manual gates)
3. Quick start: `cd examples/support-triage && ao daemon start`
4. Agent roster table
5. How classification works (category, priority, team routing)
6. Decision contracts explained (approve/override/escalate, escalate/monitor/resolved)
7. Manual gates (where humans participate)
8. Configuration (routing rules, SLA thresholds, escalation policies)
9. Knowledge base integration (how KB articles inform response drafts)
10. Adding real tickets (replacing sample data, connecting to ticketing systems)
11. Scheduled workflows (monitoring cadence, weekly KB review)
12. AO features demonstrated
13. Requirements (no API keys needed — uses sample data)
