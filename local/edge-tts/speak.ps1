# Edge TTS：温柔女声 + 小体积 MP3（转发到 speak.py）
param(
    [string]$Text = "你好，这是微软 Edge 温柔女声试听。",
    [string]$Out = "speech.mp3",
    [string]$Voice = "zh-CN-XiaoxiaoNeural",
    [string]$Bitrate = "32k",
    [int]$SampleRate = 16000
)

$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

python -c "import edge_tts,imageio_ffmpeg" 2>$null
if ($LASTEXITCODE -ne 0) {
    Write-Host "Installing edge-tts imageio-ffmpeg..."
    python -m pip install -q edge-tts imageio-ffmpeg
}

python speak.py -t $Text -o $Out -v $Voice --bitrate $Bitrate --sample-rate $SampleRate
