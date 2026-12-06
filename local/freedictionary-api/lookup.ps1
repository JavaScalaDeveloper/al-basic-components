# FreeDictionaryAPI 查词（Wiktionary 多语对译）
param(
    [Parameter(Mandatory = $true)]
    [string]$Word,
    [string]$Langs = "ja,fr,de",
    [string]$Lang = "en"
)

$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot
python lookup.py -w $Word --lang $Lang --langs $Langs
