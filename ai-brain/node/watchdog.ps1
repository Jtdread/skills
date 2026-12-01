# Runs every 10 minutes. Writes problems to the vault inbox; silent when healthy.
. "$PSScriptRoot\..\brain.config.ps1"
$alerts = Join-Path $VAULT "00-Inbox\Brain-Alerts.md"
$now = Get-Date -Format "yyyy-MM-dd HH:mm"
$problems = @()

try { Invoke-RestMethod "http://127.0.0.1:$API_PORT/health" -TimeoutSec 15 | Out-Null }
catch { $problems += "Hindsight API not healthy on port ${API_PORT}: $($_.Exception.Message)" }

try { Invoke-RestMethod "http://127.0.0.1:$LLAMA_PORT/health" -TimeoutSec 15 | Out-Null }
catch { $problems += "llama.cpp server not answering on port ${LLAMA_PORT}" }

$ts = Get-Command tailscale -ErrorAction SilentlyContinue
if ($ts) {
  $state = (tailscale status --json | ConvertFrom-Json).BackendState
  if ($state -ne "Running") { $problems += "Tailscale state is '$state', satellites cannot reach the node" }
}

$freeGB = [math]::Round((Get-PSDrive ($HINDSIGHT_HOME.Substring(0,1))).Free / 1GB)
if ($freeGB -lt 20) { $problems += "Low disk: $freeGB GB free" }

if ($problems.Count -gt 0) {
  if (-not (Test-Path $alerts)) { Set-Content $alerts "# Brain alerts`n" -Encoding UTF8 }
  Add-Content $alerts ("`n## $now`n" + (($problems | ForEach-Object { "- $_" }) -join "`n")) -Encoding UTF8
}
