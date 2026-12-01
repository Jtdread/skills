# Phase 7: test across machines

Paste into Claude Code on machine A:

> Retain one fact to bank <BANK> with the context "cross-machine test": "The test phrase is purple octopus." Then tell me to open a fresh session on another machine and ask it: what is the purple octopus?

Then on machine B, in a fresh session, ask: **what is the purple octopus?**

It should recall the phrase from the bank. If it does, the brain is shared. If not, check in order: `claude mcp list` on B, `http://<NODE>:8888/health` from B, Tailscale status, the firewall rules.
