# Phase 5 (node): PRINTS the firewall commands. Applies nothing. You run them
# yourself in an elevated PowerShell after reading them.
. "$PSScriptRoot\..\brain.config.ps1"
@"
# Allow the memory ports only from Tailscale addresses (100.64.0.0/10)
New-NetFirewallRule -DisplayName "Brain API (Tailscale only)" -Direction Inbound -Protocol TCP -LocalPort $API_PORT -RemoteAddress 100.64.0.0/10 -Action Allow -Profile Any
New-NetFirewallRule -DisplayName "Brain UI (Tailscale only)"  -Direction Inbound -Protocol TCP -LocalPort $UI_PORT  -RemoteAddress 100.64.0.0/10 -Action Allow -Profile Any

# Block them from everywhere else. A block rule beats an allow rule in Windows
# Firewall, so the block covers only addresses OUTSIDE the Tailscale range.
New-NetFirewallRule -DisplayName "Brain ports (block non-Tailscale)" -Direction Inbound -Protocol TCP -LocalPort $API_PORT,$UI_PORT -RemoteAddress 0.0.0.0-100.63.255.255,100.128.0.0-255.255.255.255 -Action Block -Profile Any

# llama.cpp stays on 127.0.0.1 and needs no rule.
# Never port-forward these on your router. Never use Tailscale Funnel for them.
"@
""
"Then paste tailscale-acl.hujson into the Tailscale admin console (Access controls)"
"and tag this machine: tailscale up --advertise-tags=tag:node   (after the ACL is saved)"
