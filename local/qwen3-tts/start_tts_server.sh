#!/usr/bin/env bash
set -euo pipefail
ROOT="${QWEN_TTS_ROOT:-/c/Workspaces/other/Qwen3-TTS-Openai-Fastapi}"
cd "$ROOT"
exec powershell.exe -NoProfile -ExecutionPolicy Bypass -File "./start_local.ps1"
