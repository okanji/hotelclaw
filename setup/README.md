# Ocean View Hotel — Multi-Agent Deployment

## Architecture

```
WhatsApp (agency account)
    │
    ├── General Group ──────→ ov-orchestrator (coordinator)
    │                              ├── sessions_send → ov-reservations
    │                              ├── sessions_send → ov-marketing  
    │                              └── sessions_send → ov-maintenance
    │
    ├── Reservations Group ─→ ov-reservations (specialist)
    ├── Marketing Group ────→ ov-marketing (specialist)
    └── Maintenance Group ──→ ov-maintenance (specialist)
```

## Agents

| Agent | Role | Model | Group |
|-------|------|-------|-------|
| `ov-orchestrator` | General coordination, cross-dept delegation | Sonnet 4.6 | General |
| `ov-reservations` | Bookings, availability, guest inquiries | Sonnet 4.6 | Reservations |
| `ov-marketing` | Reviews, social, promotions, brand | Sonnet 4.6 | Marketing |
| `ov-maintenance` | Facility issues, work orders, vendors | Sonnet 4.6 | Maintenance |

## Cron Jobs (Scheduled Reports)

| Job | Agent | Schedule | Delivers To |
|-----|-------|----------|-------------|
| Daily Morning Report | orchestrator | 7:00 AM daily | General group |
| Daily Evening Wrap-up | orchestrator | 9:00 PM daily | General group |
| Reservations Daily Brief | reservations | 6:30 AM daily | Reservations group |
| Maintenance Daily Brief | maintenance | 6:30 AM daily | Maintenance group |
| Marketing Weekly Brief | marketing | 9:00 AM Monday | Marketing group |
| Weekly Operations Review | orchestrator | 10:00 AM Monday | General group |

## Setup Steps

### 1. Link WhatsApp
```bash
openclaw channels login --channel whatsapp --account agency
# Scan QR code with company phone
```

### 2. Get Group JIDs
Have the hotel add your company number to all 4 groups. Then:
```bash
openclaw gateway start
openclaw logs --follow
# Send a test message in each group — look for group JIDs in logs
```

### 3. Update Config
Replace placeholder JIDs in `~/.openclaw/openclaw.json`:
- `GENERAL_GROUP_JID@g.us` → actual JID
- `RESERVATIONS_GROUP_JID@g.us` → actual JID  
- `MARKETING_GROUP_JID@g.us` → actual JID
- `MAINTENANCE_GROUP_JID@g.us` → actual JID

They appear in **both** `bindings` and `channels.whatsapp.groups`.

Also update `setup/setup-cron-jobs.sh` with:
- Correct timezone (`TZ` variable)
- Same group JIDs

### 4. Restart Gateway
```bash
openclaw gateway restart
openclaw agents list --bindings
openclaw channels status --probe
```

### 5. Set Up Cron Jobs
```bash
bash setup/setup-cron-jobs.sh
openclaw cron list
```

### 6. Test
- @mention each agent in its group
- Verify the orchestrator delegates cross-department questions
- Force-run a cron job: `openclaw cron run <jobId>`

### 7. Validate
```bash
bash setup/validate-setup.sh
```

## Scaling to Hotel #2

1. Create 4 new agents with a different prefix (e.g., `gv-*`)
2. Add new bindings for Hotel #2's group JIDs
3. Add new group JIDs to `channels.whatsapp.groups`
4. Write SOUL.md files for each new agent (with Hotel #2 specifics)
5. Duplicate cron jobs with Hotel #2 prefix and group targets
6. Restart gateway

Same WhatsApp account, same gateway instance. Just new agents + bindings.

## Key Config Details

- **Mention gating:** Agents only respond when @mentioned (e.g., `@reservations`)
- **DMs disabled:** Nobody can DM the company number directly
- **Agent-to-agent:** Orchestrator can send to any specialist, ping-pong limited to 1 turn
- **Session reset:** Group sessions auto-reset after 8 hours idle
- **Ack reaction:** 👀 emoji on mentions to show the message was received

## Files

```
~/.openclaw/
├── openclaw.json                          # Main config
├── workspace-ov-orchestrator/
│   ├── SOUL.md                            # Orchestrator personality + rules
│   ├── AGENTS.md                          # Agent instructions
│   ├── HEARTBEAT.md                       # Periodic task config
│   └── memory/                            # Daily logs
├── workspace-ov-reservations/
│   ├── SOUL.md, AGENTS.md, HEARTBEAT.md, memory/
├── workspace-ov-marketing/
│   ├── SOUL.md, AGENTS.md, HEARTBEAT.md, memory/
├── workspace-ov-maintenance/
│   ├── SOUL.md, AGENTS.md, HEARTBEAT.md, memory/
└── workspace/
    └── setup/
        ├── setup-cron-jobs.sh             # Cron job installer
        └── validate-setup.sh              # Setup validator
```
