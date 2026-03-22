#!/usr/bin/env bash
# =============================================================================
# Hotel Multi-Agent Cron Jobs Setup
# =============================================================================
# Run this AFTER:
#   1. WhatsApp is linked (openclaw channels login --channel whatsapp --account agency)
#   2. Group JIDs are configured in openclaw.json
#   3. Gateway is running (openclaw gateway start)
#
# Usage:
#   bash setup/setup-cron-jobs.sh
#
# Edit the TIMEZONE and GROUP JID variables below before running.
# =============================================================================

set -euo pipefail

# ---- CONFIGURE THESE ----
TZ="UTC"  # Change to hotel timezone, e.g. "America/New_York", "Europe/London", "Asia/Bangkok"

# WhatsApp group JIDs (replace with actual JIDs after linking)
GENERAL_GROUP="GENERAL_GROUP_JID@g.us"
RESERVATIONS_GROUP="RESERVATIONS_GROUP_JID@g.us"
MARKETING_GROUP="MARKETING_GROUP_JID@g.us"
MAINTENANCE_GROUP="MAINTENANCE_GROUP_JID@g.us"
# --------------------------

echo "🏨 Setting up Ocean View Hotel cron jobs..."
echo "   Timezone: ${TZ}"
echo ""

# --------------------------------------------------------------------------
# 1. DAILY MORNING REPORT — Orchestrator (General Group)
#    Runs every day at 7:00 AM hotel time
#    Compiles overnight activity across all departments
# --------------------------------------------------------------------------
echo "📋 Adding: Daily Morning Report (Orchestrator)..."
openclaw cron add \
  --name "OV Daily Morning Report" \
  --description "Daily morning operations summary for Ocean View Hotel" \
  --cron "0 7 * * *" \
  --tz "${TZ}" \
  --session isolated \
  --agent ov-orchestrator \
  --message "Generate the Daily Morning Report for Ocean View Hotel.

Review the last 24 hours of activity across all departments. Structure the report as:

*🏨 Ocean View — Daily Morning Report*
*Date:* [today's date]

*📊 Overview*
- Total messages processed yesterday
- Any unresolved issues carried over

*🛏️ Reservations*
- Check-ins today / Check-outs today
- Occupancy status
- Any booking issues or special requests

*📢 Marketing*
- New reviews received (and response status)
- Active promotions status
- Upcoming campaigns

*🔧 Maintenance*
- Open work orders (by priority)
- Completed yesterday
- Scheduled maintenance today

*⚠️ Action Items*
- List anything requiring immediate attention

Keep it concise. Use WhatsApp formatting (bold, not tables)." \
  --announce \
  --channel whatsapp \
  --to "${GENERAL_GROUP}" \
  --best-effort-deliver \
  --exact

echo "   ✅ Done"

# --------------------------------------------------------------------------
# 2. DAILY EVENING WRAP-UP — Orchestrator (General Group)
#    Runs every day at 9:00 PM hotel time
#    End-of-day summary and next-day prep
# --------------------------------------------------------------------------
echo "📋 Adding: Daily Evening Wrap-up (Orchestrator)..."
openclaw cron add \
  --name "OV Daily Evening Wrap-up" \
  --description "End-of-day summary and next-day preparation" \
  --cron "0 21 * * *" \
  --tz "${TZ}" \
  --session isolated \
  --agent ov-orchestrator \
  --message "Generate the Daily Evening Wrap-up for Ocean View Hotel.

Summarize today's activity and prep for tomorrow:

*🏨 Ocean View — Evening Wrap-up*
*Date:* [today's date]

*✅ Resolved Today*
- Issues that were closed/resolved

*🔄 Carried Forward*
- Open items moving to tomorrow

*📅 Tomorrow's Prep*
- Expected check-ins/check-outs
- Scheduled maintenance
- Any special events or VIP arrivals

*💡 Notes*
- Anything the night team should know

Keep it brief. Use WhatsApp formatting." \
  --announce \
  --channel whatsapp \
  --to "${GENERAL_GROUP}" \
  --best-effort-deliver \
  --exact

echo "   ✅ Done"

# --------------------------------------------------------------------------
# 3. RESERVATIONS DAILY BRIEF — Reservations Agent
#    Runs every day at 6:30 AM hotel time (before morning report)
#    Arrivals, departures, occupancy
# --------------------------------------------------------------------------
echo "📋 Adding: Reservations Daily Brief..."
openclaw cron add \
  --name "OV Reservations Daily Brief" \
  --description "Daily reservations status: arrivals, departures, occupancy" \
  --cron "30 6 * * *" \
  --tz "${TZ}" \
  --session isolated \
  --agent ov-reservations \
  --message "Generate the daily Reservations Brief for Ocean View Hotel.

*🛏️ Reservations Brief*
*Date:* [today's date]

*Arrivals Today:* List expected check-ins (guest count, room types, special requests)
*Departures Today:* List expected check-outs
*Occupancy:* Current rate and forecast for next 3 days
*Alerts:* Overbooking risks, unconfirmed reservations, payment issues
*Special Requests:* Early check-in, late checkout, accessibility, celebrations

Review your workspace memory for any notes from yesterday. Use WhatsApp formatting." \
  --announce \
  --channel whatsapp \
  --to "${RESERVATIONS_GROUP}" \
  --best-effort-deliver \
  --exact

echo "   ✅ Done"

# --------------------------------------------------------------------------
# 4. MAINTENANCE DAILY BRIEF — Maintenance Agent
#    Runs every day at 6:30 AM hotel time
#    Open work orders, scheduled maintenance, priorities
# --------------------------------------------------------------------------
echo "📋 Adding: Maintenance Daily Brief..."
openclaw cron add \
  --name "OV Maintenance Daily Brief" \
  --description "Daily maintenance status: open work orders and scheduled tasks" \
  --cron "30 6 * * *" \
  --tz "${TZ}" \
  --session isolated \
  --agent ov-maintenance \
  --message "Generate the daily Maintenance Brief for Ocean View Hotel.

*🔧 Maintenance Brief*
*Date:* [today's date]

*🔴 Emergency/Urgent Open*
- List any critical or urgent open work orders

*🟡 Standard Open*
- List standard priority work orders

*📅 Scheduled Today*
- Preventive maintenance tasks
- Vendor visits
- Inspections

*✅ Completed Yesterday*
- Work orders closed

*📦 Supply Notes*
- Any parts/supplies needed or on order

Review your workspace memory for tracked issues. Use WhatsApp formatting." \
  --announce \
  --channel whatsapp \
  --to "${MAINTENANCE_GROUP}" \
  --best-effort-deliver \
  --exact

echo "   ✅ Done"

# --------------------------------------------------------------------------
# 5. MARKETING WEEKLY BRIEF — Marketing Agent
#    Runs every Monday at 9:00 AM hotel time
#    Review performance, upcoming campaigns, review status
# --------------------------------------------------------------------------
echo "📋 Adding: Marketing Weekly Brief..."
openclaw cron add \
  --name "OV Marketing Weekly Brief" \
  --description "Weekly marketing review: reviews, campaigns, social media" \
  --cron "0 9 * * 1" \
  --tz "${TZ}" \
  --session isolated \
  --agent ov-marketing \
  --message "Generate the Weekly Marketing Brief for Ocean View Hotel.

*📢 Marketing Weekly Brief*
*Week of:* [date range]

*⭐ Reviews This Week*
- New reviews received (count by platform)
- Average rating
- Reviews needing response

*📱 Social Media*
- Posts published / engagement highlights
- Content ideas for next week

*🎯 Active Promotions*
- Current campaigns and their status
- Upcoming promotions to prepare

*💡 Recommendations*
- Any trends or opportunities noticed
- Competitor activity worth noting

Review your workspace memory for campaign tracking. Use WhatsApp formatting." \
  --announce \
  --channel whatsapp \
  --to "${MARKETING_GROUP}" \
  --best-effort-deliver \
  --exact

echo "   ✅ Done"

# --------------------------------------------------------------------------
# 6. WEEKLY OPS REVIEW — Orchestrator (General Group)
#    Runs every Monday at 10:00 AM hotel time
#    Cross-department weekly summary
# --------------------------------------------------------------------------
echo "📋 Adding: Weekly Operations Review..."
openclaw cron add \
  --name "OV Weekly Operations Review" \
  --description "Weekly cross-department operations review" \
  --cron "0 10 * * 1" \
  --tz "${TZ}" \
  --session isolated \
  --agent ov-orchestrator \
  --message "Generate the Weekly Operations Review for Ocean View Hotel.

*🏨 Ocean View — Weekly Operations Review*
*Week of:* [date range]

*📊 Key Metrics*
- Messages processed this week (by department)
- Issues raised / resolved / carried over
- Response time trends

*🛏️ Reservations Highlights*
- Occupancy trend this week
- Notable booking patterns

*📢 Marketing Highlights*
- Review summary
- Campaign performance

*🔧 Maintenance Highlights*
- Work orders completed vs opened
- Recurring issues

*🎯 Focus for Next Week*
- Top priorities across departments
- Upcoming events or deadlines

Use WhatsApp formatting. Keep it actionable." \
  --announce \
  --channel whatsapp \
  --to "${GENERAL_GROUP}" \
  --best-effort-deliver \
  --exact

echo "   ✅ Done"

echo ""
echo "🎉 All cron jobs created!"
echo ""
echo "Verify with: openclaw cron list"
echo "Test a job:  openclaw cron run <jobId>"
echo ""
echo "📌 Remember to update the TIMEZONE and GROUP JIDs in this script"
echo "   if they still have placeholder values."
