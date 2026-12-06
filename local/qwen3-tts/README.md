# Qwen3-TTS（本地）

只用本机工程：`C:\Workspaces\other\Qwen3-TTS-Openai-Fastapi`  
模型：ModelScope 本地 `0.6B-CustomVoice`  
接口：http://localhost:8880

## 启动

```powershell
cd C:\Workspaces\other\Qwen3-TTS-Openai-Fastapi
.\start_local.ps1
```

或从本目录：

```powershell
cd C:\Workspaces\person\al-basic-components\local\qwen3-tts
.\start_tts_server.ps1
```

起来后打开 http://localhost:8880/docs

## 生成语音

另开终端：

```powershell
cd C:\Workspaces\person\al-basic-components\local\qwen3-tts
.\speak.ps1 -Text "Hello, this is a test." -Voice Serena -Out "outputs\speech.mp3"
```

不要直接在 PowerShell 里敲 `curl`（会变成 `Invoke-WebRequest`，容易把 JSON 弄坏）。

## 说明

| 项 | 值 |
|----|-----|
| 工程 | `QWEN_TTS_ROOT` 默认 `C:\Workspaces\other\Qwen3-TTS-Openai-Fastapi` |
| 模型 | 仅本地 ModelScope 缓存，不走 HuggingFace |
| CPU | `CPU_THREADS=12`（温和；勿再开 ACTIVE 忙等） |
| 体积 | 默认 `TTS_MP3_BITRATE=32k` + `TTS_EXPORT_SR=16000`；要再小可改 `24k` / `opus` |
| 产物 | `outputs/` |
