# AI brain kit

A ready-to-run build of the "Build Your Own Local AI Brain" guide: one always-on Windows **node** runs a Hindsight memory server and a local llama.cpp model; every other machine (a **satellite**) reaches it over Tailscale; an Obsidian **vault** holds the full documents.

```
node (always on, wired)          satellites (any laptop)        vault (Obsidian, synced)
  Hindsight  :8888 API + MCP  <--- Claude Code + /wrap   <--->   06-System/System-Map.md ...
  dashboard  :9999                 rules in ~/.claude/CLAUDE.md
  llama.cpp  127.0.0.1:8080        (Tailscale only, never public)
  watchdog 10 min, backup 04:00
```

## Before you start (you, by hand)

1. **Name things** and fill in [`brain.config.ps1`](./brain.config.ps1): node name, bank, vault path, projects path, model file.
2. **Node power:** never sleep (screen off is fine), BIOS "restore on AC power loss", stay signed in after reboot (automatic sign-in is a security trade-off: decide on purpose), Windows Update active hours, DHCP reservation, wired Ethernet, ideally a small UPS.
3. **Install:** Tailscale on every device (one account), Obsidian plus a synced vault on every machine, Claude Code, and on the node `uv`, Node.js LTS, Git, and a llama.cpp build (Windows ARM: pick the ARM build).
4. **Download one model** at 4-bit (GGUF, for example a 27B-class `Q4_K_M`, about 16 GB). One big model at a time.

## Build order

Run on the node from an ordinary PowerShell in this folder unless noted.

| Phase | Who | Run | What it does |
|---|---|---|---|
| 0 | agent | `node\00-check-hardware.ps1` | Reports OS, CPU, RAM, GPU, disk, tools. Changes nothing. |
| 1 | agent | `node\01-new-vault.ps1` | Creates the 7 vault folders and the system files. Never overwrites. |
| 2 | agent | `node\02-install-hindsight.ps1` | Installs `hindsight-api` (pinned) in its own venv with uv. |
| 3 | agent | `node\03-start-llama.ps1`, then `node\start-hindsight.ps1` | Starts the model on localhost, then Hindsight pointed at it. Check `http://127.0.0.1:8888/health`. |
| 4 | you approve | `node\04-register-tasks.ps1` | Shows each scheduled task and waits for `yes`: model, Hindsight (restart every minute), watchdog every 10 min, 04:00 backup keeping 14. |
| 5 | you | `node\05-firewall.ps1` | Prints firewall rules (8888 and 9999 from 100.64.0.0/10 only) for you to run elevated. Paste [`tailscale-acl.hujson`](./node/tailscale-acl.hujson) into the Tailscale admin console and tag the node `tag:node`. |
| 6 | agent | `satellite\connect-satellite.ps1` (Windows) or `satellite/connect-satellite.sh` (macOS/Linux) on every machine, the node included | Checks health, `claude mcp add ... hindsight http://<NODE>:8888/mcp/<BANK>/`, backs up and appends [the rules block](./satellite/CLAUDE-rules.md), installs [`/wrap`](./satellite/skills/wrap/SKILL.md), registers the machine. |
| 7 | agent | [`prompts/07-cross-machine-test.md`](./prompts/07-cross-machine-test.md) | Save "purple octopus" on one machine, recall it on another. |
| 8 | agent | [`prompts/08-teach-it-who-you-are.md`](./prompts/08-teach-it-who-you-are.md) | Turns your AI-app memory exports into About Me files and durable facts. |

The first Hindsight start downloads the embedded database and embedding models: wait for it. If the embedded database will not start on your CPU, stop and use WSL2.

## Verify on your version

These are the spots the public Hindsight README (v1.3.0) does not spell out, so check them once against the docs for the version you pinned:

- **LLM base URL variable** in [`start-hindsight.ps1`](./node/start-hindsight.ps1) (`HINDSIGHT_API_LLM_BASE_URL` with provider `llamacpp`). If startup errors, check the configuration page and fix the name.
- **Dashboard on 9999:** documented for the Docker image only. Add a fifth task in `04-register-tasks.ps1` if you install the UI natively.
- **Backup:** there is no documented export command, so [`backup.ps1`](./node/backup.ps1) stops Hindsight for about a minute at 04:00 and zips the embedded Postgres folder (`$PG0_DIR`; confirm the path after first start). Restore steps are at the bottom of the script.
- **llama.cpp flags:** `--reasoning-budget 0` turns thinking off on recent builds; older builds may need a different flag.

## Rules that keep it working

- No automatic capture plugins. Agents save one short fact at wrap-up.
- The bank holds facts, the vault holds documents. Never retain transcripts.
- Every fact gets a real context, never "general" (Hindsight drops those).
- A retain that times out may have landed: recall before retrying.
- Recall for lookups; reflect (1 to 2 minutes) only for composed answers.
- The vault and the bank do not update each other: change both.
- One bank for everything.
- When the local model changes, update Hindsight's model target too.
- Thinking off for the everyday model; keep a separate deep model.
- Agents use port 8888, never the dashboard port.
- Code lives in the projects folder, never in the vault.
- If the node is down, agents say so. No fallback brain.
- A cloud subscription can be the memory server's model, but automated calls on a personal plan may break the provider's terms. The local model avoids that.
