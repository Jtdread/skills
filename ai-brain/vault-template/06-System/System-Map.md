# System map

**What this is:** my AI brain. One always-on node holds the memory; every agent on every machine reaches it over Tailscale.

## Where the truth lives
- **Memory bank `<BANK>`** on `<NODE>` (Hindsight, port 8888, MCP at `http://<NODE>:8888/mcp/<BANK>/`): short durable facts, found in seconds.
- **This vault**: full documents (project notes, runbooks, reference). Agents open only the files recall points to.
- **Code**: `<PROJECTS>\<Name>`, never in the vault.

The bank and the vault do not update each other. When a fact changes, change both.

## Machines
| Machine | Role | Runs |
|---|---|---|
| <NODE> | node, always on, wired | Hindsight (8888), dashboard (9999), llama.cpp (localhost), watchdog, backup |
| (add each satellite) | satellite | Claude Code, connected to the bank |

## Ports
- 8888: API and MCP. Agents use this one.
- 9999: dashboard only. Agents never call it.

## If the node is down
Say so. Never save to a fallback, never route around Tailscale. Alerts land in `00-Inbox/Brain-Alerts.md`.
