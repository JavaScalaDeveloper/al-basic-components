$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot
.\speak.ps1 -Text "Hello, this is a test." -Out "outputs\speech.mp3" -Voice Serena -Format mp3 -Speed 1.5
