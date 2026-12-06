param([string]$Text = "你好，这是本地 Qwen3 TTS。")
$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot
.\speak.ps1 -Text $Text -Out "outputs\custom.mp3" -Voice Serena -Format mp3 -Speed 1.5
