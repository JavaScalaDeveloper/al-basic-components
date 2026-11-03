$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot
Write-Host ">>> Bilibili 中→英"
.\translate.ps1 -Text "你好，世界。"
Write-Host ">>> Bilibili 英→中"
.\translate.ps1 -Text "Hello, world." -To "中文"
Write-Host ">>> MyMemory en→de"
.\translate.ps1 -Provider mymemory -Text "apple" -From en -To de
