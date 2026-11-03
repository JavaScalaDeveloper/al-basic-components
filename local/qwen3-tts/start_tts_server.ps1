# 转发到 Qwen3-TTS-Openai-Fastapi\start_local.ps1
$ErrorActionPreference = "Stop"
$root = if ($env:QWEN_TTS_ROOT) { $env:QWEN_TTS_ROOT } else { "C:\Workspaces\other\Qwen3-TTS-Openai-Fastapi" }
$start = Join-Path $root "start_local.ps1"
if (-not (Test-Path $start)) { throw "找不到 $start ，请设置 QWEN_TTS_ROOT" }
Set-Location $root
& $start
