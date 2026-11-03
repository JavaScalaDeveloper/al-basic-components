param([string]$Text = "你好，这是温柔女声试听。")
$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot
.\speak.ps1 -Text $Text -Out "custom.mp3"
