# Phase 4 (node): create the always-on scheduled tasks. Asks before each one.
# Tasks run as you, at sign-in (the node must stay signed in after a reboot).
. "$PSScriptRoot\..\brain.config.ps1"
$here = $PSScriptRoot
$user = "$env:USERDOMAIN\$env:USERNAME"
$ps   = "powershell.exe"
function Arg($script) { "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$here\$script`"" }

$atLogon = New-ScheduledTaskTrigger -AtLogOn -User $user
$every10 = New-ScheduledTaskTrigger -Once -At (Get-Date).Date -RepetitionInterval (New-TimeSpan -Minutes 10)
$daily4  = New-ScheduledTaskTrigger -Daily -At "04:00"
$keepUp  = New-ScheduledTaskSettingsSet -RestartCount 999 -RestartInterval (New-TimeSpan -Minutes 1) `
             -ExecutionTimeLimit ([TimeSpan]::Zero) -StartWhenAvailable -AllowStartIfOnBatteries
$short   = New-ScheduledTaskSettingsSet -ExecutionTimeLimit (New-TimeSpan -Minutes 30) -StartWhenAvailable

$tasks = @(
  @{ Name="Brain-Llama";     Arg=(Arg "03-start-llama.ps1");   Trig=$atLogon; Set=$keepUp; Why="llama.cpp model server on 127.0.0.1:$LLAMA_PORT, restarts every minute on failure" },
  @{ Name="Brain-Hindsight"; Arg=(Arg "start-hindsight.ps1");  Trig=$atLogon; Set=$keepUp; Why="Hindsight API + MCP on port $API_PORT, restarts every minute on failure" },
  @{ Name="Brain-Watchdog";  Arg=(Arg "watchdog.ps1");         Trig=$every10; Set=$short;  Why="health check every 10 min, problems go to $VAULT\00-Inbox\Brain-Alerts.md" },
  @{ Name="Brain-Backup";    Arg=(Arg "backup.ps1");           Trig=$daily4;  Set=$short;  Why="daily 04:00 copy of bank '$BANK' to $BACKUP_DIR, keeps $BACKUP_KEEP" }
)
# Dashboard (port $UI_PORT): Hindsight's README only documents the UI in its Docker
# image. If you install the control-plane UI, add a fifth task the same way.

foreach ($t in $tasks) {
  ""
  "Task:    $($t.Name)"
  "Does:    $($t.Why)"
  "Command: $ps $($t.Arg)"
  "Changes: adds a Windows scheduled task under your user (remove with Unregister-ScheduledTask $($t.Name))"
  if ((Read-Host "Create it? (yes/no)") -ne "yes") { "skipped"; continue }
  $action = New-ScheduledTaskAction -Execute $ps -Argument $t.Arg -WorkingDirectory $here
  Register-ScheduledTask -TaskName $t.Name -Action $action -Trigger $t.Trig -Settings $t.Set `
    -User $user -RunLevel Limited -Force | Out-Null
  "created"
}
