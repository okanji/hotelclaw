#!/usr/bin/env bash
# =============================================================================
# Ocean View Hotel — Full Setup Checklist
# =============================================================================
# This script validates your setup and guides you through remaining steps.
# Run it after editing openclaw.json with real group JIDs.
#
# Usage: bash setup/validate-setup.sh
# =============================================================================

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

pass() { echo -e "  ${GREEN}✅ $1${NC}"; }
warn() { echo -e "  ${YELLOW}⚠️  $1${NC}"; }
fail() { echo -e "  ${RED}❌ $1${NC}"; }

echo "🏨 Ocean View Hotel — Setup Validation"
echo "======================================="
echo ""

# Check agents
echo "1. Agents"
for agent in ov-orchestrator ov-reservations ov-marketing ov-maintenance; do
  if [ -d ~/.openclaw/agents/${agent} ]; then
    pass "${agent} exists"
  else
    fail "${agent} missing — run: openclaw agents add ${agent}"
  fi
done
echo ""

# Check workspaces + SOUL.md
echo "2. Agent Workspaces"
for agent in ov-orchestrator ov-reservations ov-marketing ov-maintenance; do
  ws=~/.openclaw/workspace-${agent}
  if [ -f "${ws}/SOUL.md" ]; then
    pass "${agent}/SOUL.md exists"
  else
    fail "${agent}/SOUL.md missing"
  fi
  if [ -f "${ws}/AGENTS.md" ]; then
    pass "${agent}/AGENTS.md exists"
  else
    fail "${agent}/AGENTS.md missing"
  fi
done
echo ""

# Check config for placeholder JIDs
echo "3. Configuration"
if [ -f ~/.openclaw/openclaw.json ]; then
  pass "openclaw.json exists"
  if grep -q "GENERAL_GROUP_JID" ~/.openclaw/openclaw.json; then
    warn "Placeholder JIDs still in config — replace with real WhatsApp group JIDs"
  else
    pass "No placeholder JIDs found"
  fi
else
  fail "openclaw.json missing"
fi
echo ""

# Check WhatsApp
echo "4. WhatsApp"
if [ -d ~/.openclaw/credentials/whatsapp/agency ]; then
  if [ -f ~/.openclaw/credentials/whatsapp/agency/creds.json ]; then
    pass "WhatsApp agency account linked"
  else
    warn "WhatsApp agency directory exists but no creds — run: openclaw channels login --channel whatsapp --account agency"
  fi
else
  warn "WhatsApp not linked yet — run: openclaw channels login --channel whatsapp --account agency"
fi
echo ""

# Check gateway
echo "5. Gateway"
if openclaw gateway status 2>&1 | grep -q "RPC probe: ok"; then
  pass "Gateway is running"
else
  warn "Gateway not running — start with: openclaw gateway start"
fi
echo ""

# Check cron jobs
echo "6. Cron Jobs"
if openclaw cron list 2>&1 | grep -q "OV"; then
  pass "Cron jobs found"
  openclaw cron list 2>&1 | grep "OV" | while read -r line; do
    echo "     ${line}"
  done
else
  warn "No cron jobs yet — run: bash setup/setup-cron-jobs.sh (after gateway is running)"
fi
echo ""

echo "======================================="
echo "Done. Fix any ❌ or ⚠️ items above."
