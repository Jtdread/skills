# AI brain settings. Edit these once; every node script reads this file.
# Call machines by their own names, never by chip or brand.

$NODE     = "brain-node"          # the node's Tailscale machine name
$BANK     = "nasos"               # the one memory bank (usually your first name)
$VAULT    = "C:\Vault"            # Obsidian vault path on the node
$PROJECTS = "C:\Projects"         # where code lives (never inside the vault)

# Hindsight (memory server). Pin one version so backups always restore.
$HINDSIGHT_VERSION = "1.3.0"
$HINDSIGHT_HOME    = "$env:USERPROFILE\hindsight"   # venv, logs, start script
$API_PORT          = 8888                            # API + MCP
$UI_PORT           = 9999                            # dashboard (different port on purpose)

# Embedded Postgres data folder (what the backup copies). Check the real path
# after first start: look for a ".pg0" folder in your user profile.
$PG0_DIR           = "$env:USERPROFILE\.pg0"
$BACKUP_DIR        = "D:\BrainBackups"
$BACKUP_KEEP       = 14

# Local model (llama.cpp server on localhost only).
$LLAMA_SERVER      = "C:\llama.cpp\llama-server.exe"
$MODEL_PATH        = "C:\models\your-27b-model-Q4_K_M.gguf"   # 4-bit, about 16 GB for 27B
$LLAMA_PORT        = 8080
$LLAMA_CTX         = 32768
$MODEL_NAME        = "local"      # name the server reports to OpenAI-style clients
