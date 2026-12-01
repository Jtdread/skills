# Phase 6 (each Windows satellite): connect Claude Code to the brain.
# Usage: .\connect-satellite.ps1 -Node brain-node -Bank nasos -Vault C:\Vault -Projects C:\Projects
param([Parameter(Mandatory)]$Node, [Parameter(Mandatory)]$Bank,
      [Parameter(Mandatory)]$Vault, [Parameter(Mandatory)]$Projects)
$ErrorActionPreference = "Stop"

try { Invoke-RestMethod "http://${Node}:8888/health" -TimeoutSec 15 | Out-Null; "node healthy" }
catch { throw "Cannot reach http://${Node}:8888/health. Is Tailscale on? Do not route around it." }

claude mcp add --transport http --scope user hindsight "http://${Node}:8888/mcp/$Bank/"
claude mcp list

$claudeDir = Join-Path $env:USERPROFILE ".claude"
$md = Join-Path $claudeDir "CLAUDE.md"
New-Item -ItemType Directory -Force $claudeDir | Out-Null
if (Test-Path $md) {
  Copy-Item $md "$md.bak-$(Get-Date -Format yyyyMMdd-HHmmss)"
  if (Select-String -Path $md -Pattern "^# My AI brain" -Quiet) { "rules block already present, left as is" ; $skipRules = $true }
}
if (-not $skipRules) {
  $rules = (Get-Content "$PSScriptRoot\CLAUDE-rules.md" -Raw) -replace '<NODE>',$Node -replace '<BANK>',$Bank `
           -replace '<VAULT>',$Vault -replace '<PROJECTS>',$Projects
  Add-Content $md "`n$rules" -Encoding UTF8
  "rules block added to $md"
}

$skill = Join-Path $claudeDir "skills\wrap"
New-Item -ItemType Directory -Force $skill | Out-Null
Copy-Item "$PSScriptRoot\skills\wrap\SKILL.md" $skill -Force
"/wrap skill installed"

$reg = Join-Path $Vault "06-System\Agent-Registry.md"
if (Test-Path $reg) {
  Add-Content $reg "| Claude Code | $env:COMPUTERNAME | bank ``$Bank``, 02-Projects, 04-Outputs, 05-Daily, AccessLog |" -Encoding UTF8
  "registered $env:COMPUTERNAME in Agent-Registry.md"
} else { "vault not synced here yet: add this machine to Agent-Registry.md by hand" }
