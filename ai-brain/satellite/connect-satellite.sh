#!/usr/bin/env bash
# Phase 6 (each macOS/Linux satellite): connect Claude Code to the brain.
# Usage: ./connect-satellite.sh brain-node nasos ~/Vault ~/Projects
set -euo pipefail
NODE=$1 BANK=$2 VAULT=$3 PROJECTS=$4
HERE=$(cd "$(dirname "$0")" && pwd)

curl -fsS --max-time 15 "http://$NODE:8888/health" >/dev/null \
  || { echo "Cannot reach http://$NODE:8888/health. Is Tailscale on? Do not route around it."; exit 1; }
echo "node healthy"

claude mcp add --transport http --scope user hindsight "http://$NODE:8888/mcp/$BANK/"
claude mcp list

mkdir -p ~/.claude/skills/wrap
MD=~/.claude/CLAUDE.md
if [ -f "$MD" ]; then cp "$MD" "$MD.bak-$(date +%Y%m%d-%H%M%S)"; fi
if [ -f "$MD" ] && grep -q '^# My AI brain' "$MD"; then
  echo "rules block already present, left as is"
else
  { echo; sed -e "s|<NODE>|$NODE|g" -e "s|<BANK>|$BANK|g" -e "s|<VAULT>|$VAULT|g" \
      -e "s|<PROJECTS>|$PROJECTS|g" -e 's|\\|/|g' "$HERE/CLAUDE-rules.md"; } >> "$MD"
  echo "rules block added to $MD"
fi
cp "$HERE/skills/wrap/SKILL.md" ~/.claude/skills/wrap/
echo "/wrap skill installed"

REG="$VAULT/06-System/Agent-Registry.md"
if [ -f "$REG" ]; then
  echo "| Claude Code | $(hostname -s) | bank \`$BANK\`, 02-Projects, 04-Outputs, 05-Daily, AccessLog |" >> "$REG"
  echo "registered $(hostname -s) in Agent-Registry.md"
else echo "vault not synced here yet: add this machine to Agent-Registry.md by hand"; fi
