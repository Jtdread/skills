# Daily 04:00 backup of the memory bank's database. Keeps the newest $BACKUP_KEEP.
# Hindsight has no documented one-command export, so this takes a consistent copy
# of the embedded Postgres folder: stop the server, zip, start it again (about a minute).
. "$PSScriptRoot\..\brain.config.ps1"
$ErrorActionPreference = "Stop"

New-Item -ItemType Directory -Force $BACKUP_DIR | Out-Null
$stamp = Get-Date -Format "yyyy-MM-dd_HHmm"
$zip   = Join-Path $BACKUP_DIR "brain-$BANK-$stamp-v$HINDSIGHT_VERSION.zip"

Stop-ScheduledTask -TaskName "Brain-Hindsight" -ErrorAction SilentlyContinue
Get-Process hindsight-api -ErrorAction SilentlyContinue | Stop-Process -Force
Start-Sleep 10
try {
  Compress-Archive -Path $PG0_DIR -DestinationPath $zip -CompressionLevel Optimal
} finally {
  Start-ScheduledTask -TaskName "Brain-Hindsight"
}

Get-ChildItem $BACKUP_DIR -Filter "brain-$BANK-*.zip" |
  Sort-Object LastWriteTime -Descending | Select-Object -Skip $BACKUP_KEEP |
  Remove-Item -Force

# Restore: stop Brain-Hindsight, rename $PG0_DIR aside, unzip a backup in its place,
# start Brain-Hindsight. Restore only with the same Hindsight version (it is in the file name).
