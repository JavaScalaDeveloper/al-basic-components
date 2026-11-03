# Edge TTS（微软免费在线语音）

用 [edge-tts](https://github.com/rany2/edge-tts) 调用 **Microsoft Edge 在线 TTS**，无需本机大模型、无需 API Key。需能访问微软语音服务。

默认音色：**温柔女声** `zh-CN-XiaoxiaoNeural`（晓晓，Warm）。英文可改 `en-US-JennyNeural`。

产物默认在 **`outputs/`**（已 gitignore）。

---

## 安装

```powershell
pip install edge-tts imageio-ffmpeg
```

`imageio-ffmpeg` 用于把 Edge 输出再压成小体积 MP3（约 32kbps / 16kHz），无需系统安装 ffmpeg。

---

## 一键生成（推荐）

```powershell
cd local\edge-tts

# 默认：晓晓 + 小体积 mp3 → outputs/speech.mp3
.\speak.ps1 -Text "The quick brown fox jumps over the lazy dog."

# 自定义
.\speak.ps1 -Text "你好，这是温柔女声试听。" -Out "outputs\hello.mp3"

# 英文温柔女声
.\speak.ps1 -Text "Hello, this is a soft female voice." -Voice "en-US-JennyNeural"
```

跨平台也可用：

```bash
python speak.py -t "你好，这是温柔女声试听。" -o speech.mp3
```

---

## 命令行直接用

```powershell
# 原始 Edge 输出（体积偏大，约 48～64kbps 级）
edge-tts --voice zh-CN-XiaoxiaoNeural `
  --text "The quick brown fox jumps over the lazy dog." `
  --write-media outputs\raw.mp3

# 推荐：走本目录脚本，会再压到约 32k / 16kHz
.\speak.ps1 -Text "The quick brown fox jumps over the lazy dog."
```

查音色：

```powershell
edge-tts --list-voices
# 温柔向女声示例：
#   zh-CN-XiaoxiaoNeural   中文 · Warm
#   en-US-JennyNeural      英文 · Friendly, Comfort
#   en-US-MichelleNeural   英文 · Friendly, Pleasant
```

语速 / 音高（可选）：

```powershell
edge-tts -v zh-CN-XiaoxiaoNeural --rate="-10%" --pitch="-2Hz" `
  -t "稍慢一点，更柔和。" --write-media outputs\soft.mp3
```

---

## 体积说明

| 步骤 | 大致体积（短句） |
|------|------------------|
| Edge 原始 mp3 | 偏大（常见几十 KB） |
| 本脚本再编码 `32k` + `16kHz` 单声道 | 约 **1/3～1/5**，语音仍可听 |

再压：改 `speak.ps1` / `speak.py` 里 `BITRATE=24k` 或 `SAMPLE_RATE=12000`。

---

## 与 Qwen3-TTS 对比

| | Edge TTS | [Qwen3-TTS](../qwen3-tts/README.md) |
|--|----------|-------------------------------------|
| 费用 | 免费（走微软在线） | 免费（本机模型） |
| 网络 | **需要** | 可离线 |
| 安装 | `pip install edge-tts` | 需拉起本地服务 |
| 音质/音色 | 神经音色，晓晓较温柔 | 本地 CustomVoice |
| 隐私 | 文本发到微软 | 数据不出机器 |
