# 在线翻译：Bilibili（默认）或 MyMemory
param(
    [Parameter(Mandatory = $true)]
    [string]$Text,
    [ValidateSet("bilibili", "mymemory")]
    [string]$Provider = "bilibili",
    [string]$To = "",
    [string]$From = "en"
)

$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

$argsList = @("translate.py", "--provider", $Provider, "-t", $Text, "--from-lang", $From)
if ($To) { $argsList += @("--to", $To) }
python @argsList
