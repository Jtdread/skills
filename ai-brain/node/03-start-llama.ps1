# Phase 3 (node): run one llama.cpp server on localhost. Hindsight and any local
# chat agent share this one loaded model. One big model at a time.
. "$PSScriptRoot\..\brain.config.ps1"

& $LLAMA_SERVER `
  --model $MODEL_PATH `
  --alias $MODEL_NAME `
  --host 127.0.0.1 --port $LLAMA_PORT `
  --ctx-size $LLAMA_CTX `
  --n-gpu-layers 999 `
  --jinja `
  --reasoning-budget 0      # thinking off for the everyday model (80 s vs 7.5 s per answer)
