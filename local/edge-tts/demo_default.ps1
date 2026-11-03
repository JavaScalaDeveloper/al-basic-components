$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot
.\speak.ps1 -Text "The quick brown fox jumps over the lazy dog." -Out "speech.mp3"
