# Phase 1: copy the vault skeleton into $VAULT. Never overwrites existing files.
. "$PSScriptRoot\..\brain.config.ps1"
$src = Join-Path $PSScriptRoot "..\vault-template"

Get-ChildItem $src -Recurse | ForEach-Object {
  $rel  = $_.FullName.Substring((Resolve-Path $src).Path.Length).TrimStart('\')
  $dest = Join-Path $VAULT $rel
  if ($_.PSIsContainer) { New-Item -ItemType Directory -Force $dest | Out-Null; return }
  if (Test-Path $dest) { "skip (exists): $rel"; return }
  $text = (Get-Content $_.FullName -Raw) -replace '<NODE>',$NODE -replace '<BANK>',$BANK `
          -replace '<VAULT>',$VAULT -replace '<PROJECTS>',$PROJECTS
  Set-Content -Path $dest -Value $text -Encoding UTF8
  "created: $rel"
}
