# Start the Hindsight memory server, pointed at the local llama.cpp model.
# Used by hand and by the "Brain-Hindsight" scheduled task.
. "$PSScriptRoot\..\brain.config.ps1"

# Listen on all interfaces; the firewall (phase 5) lets only Tailscale in.
# For the very first local test you can set this to 127.0.0.1.
$env:HINDSIGHT_API_HOST = "0.0.0.0"
$env:HINDSIGHT_API_PORT = "$API_PORT"

# Local model through llama.cpp's OpenAI-compatible API.
# VERIFY against your installed version's configuration docs: Hindsight lists
# "llamacpp" as a provider; the base-URL variable name is the one thing the
# public README does not spell out. If startup complains, run
#   .venv\Scripts\hindsight-api --help
# and check the configuration page for the exact name.
$env:HINDSIGHT_API_LLM_PROVIDER = "llamacpp"
$env:HINDSIGHT_API_LLM_BASE_URL = "http://127.0.0.1:$LLAMA_PORT/v1"
$env:HINDSIGHT_API_LLM_MODEL    = $MODEL_NAME
$env:HINDSIGHT_API_LLM_API_KEY  = "local"   # llama.cpp ignores it

$log = Join-Path $HINDSIGHT_HOME "hindsight.log"
& "$HINDSIGHT_HOME\.venv\Scripts\hindsight-api.exe" *>> $log
exit $LASTEXITCODE   # non-zero exit lets Task Scheduler restart it
