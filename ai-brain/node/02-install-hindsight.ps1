# Phase 2 (node): install Hindsight with uv, pinned, bound to 127.0.0.1 for the first test.
# No automatic session-capture plugin is installed, on purpose.
. "$PSScriptRoot\..\brain.config.ps1"
$ErrorActionPreference = "Stop"

if (-not (Get-Command uv -ErrorAction SilentlyContinue)) { throw "uv is not installed. Install it first (you)." }

New-Item -ItemType Directory -Force $HINDSIGHT_HOME | Out-Null
Push-Location $HINDSIGHT_HOME
uv venv --python 3.12 .venv
uv pip install --python .venv\Scripts\python.exe "hindsight-api==$HINDSIGHT_VERSION"
Pop-Location

"Installed hindsight-api $HINDSIGHT_VERSION into $HINDSIGHT_HOME\.venv"
"Next: run 03-start-llama.ps1, then start-hindsight.ps1, then check:"
"  Invoke-RestMethod http://127.0.0.1:$API_PORT/health"
"The first start downloads the embedded database and embedding models; give it a few minutes."
"If the embedded database will not start on this CPU, STOP: the fallback is WSL2."
