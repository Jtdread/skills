# My AI brain
Shared memory is the Hindsight bank <BANK> on <NODE>, reached through the hindsight MCP server over Tailscale. Every agent shares this one bank.
- Start each session by reading <VAULT>\06-System\System-Map.md. Recall from the bank first, then open only the vault files the answer points to. Never load the whole vault.
- Before saying something is unknown, call recall.
- Retain only durable facts, two to four sentences, with a real context. Tag project facts project:<name> and status. Never retain transcripts.
- If a retain times out, recall for it before retrying.
- If the bank, your own memory and what I say disagree, ask me. Never reconcile silently.
- If <NODE> is unreachable, say so. Never route around Tailscale.
- Code lives in <PROJECTS>\<Name>, never in the vault. Every project gets a note in 02-Projects and a line in the index on day one.
- When I say "wrap up", follow 06-System/Wrap-Up.md: one status fact to the bank, update the project note if something durable changed, log vault writes, report in three lines.
