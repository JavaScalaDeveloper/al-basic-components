# 在线翻译（免费）

本目录收录两种无需本机模型的免费翻译接口：

| 方案 | 地址 | 特点 |
|------|------|------|
| [Bilibili Index](#一bilibili-index-翻译) | `index-translate.bilibili.com` | 对话式大模型，目标语言用自然语言写 |
| [MyMemory](#二mymemory-翻译) | `api.mymemory.translated.net` | GET 查询，用 `langpair=源|目标`（如 `en\|de`） |

统一脚本：`translate.ps1` / `translate.py`（默认 Bilibili；加 `-Provider mymemory` 切 MyMemory）。

---

## 一、Bilibili Index 翻译

OpenAI 兼容 `/v1/chat/completions`，无需 API Key。需能访问 `index-translate.bilibili.com`。

| 项 | 值 |
|----|-----|
| 地址 | `https://index-translate.bilibili.com/v1/chat/completions` |
| 模型 | `Index-Translate-35B-A3B` |
| 鉴权 | 无（公开 HTTP） |
| 返回 | 译文在 `choices[0].message.content` |

### curl

```bash
curl https://index-translate.bilibili.com/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{
    "model": "Index-Translate-35B-A3B",
    "messages": [
      {"role": "user", "content": "请将以下文本翻译为英语，直接输出翻译结果。\n\n你好，世界。"}
    ]
  }'
```

成功时大致：

```json
{
  "choices": [
    { "message": { "role": "assistant", "content": "Hello, world." } }
  ]
}
```

### 提示词

```text
请将以下文本翻译为{目标语言}，直接输出翻译结果。

{待翻译文本}
```

| 方向 | content 示例 |
|------|----------------|
| 中 → 英 | `请将以下文本翻译为英语，直接输出翻译结果。\n\n你好，世界。` |
| 英 → 中 | `请将以下文本翻译为中文，直接输出翻译结果。\n\nHello, world.` |

### 脚本

```powershell
cd local\bilibili-translate
.\translate.ps1 -Text "你好，世界。"
.\translate.ps1 -Text "Hello, world." -To "中文"
# 或
python translate.py -t "你好，世界。" --to 英语
```

PowerShell 勿直接敲 `curl`（是 `Invoke-WebRequest` 别名）；用脚本或 `curl.exe`。

---

## 二、MyMemory 翻译

[MyMemory Translated](https://mymemory.translated.net/) 公开 GET 接口，适合短句 / 单词；免费有日配额（匿名约每日限额，可看响应里的 `quotaFinished`）。

| 项 | 值 |
|----|-----|
| 地址 | `https://api.mymemory.translated.net/get` |
| 参数 | `q` = 原文；`langpair` = `源语言\|目标语言`（ISO 639，如 `en\|de`、`zh-CN\|en`） |
| 鉴权 | 无（可选邮箱提升配额，见官网） |
| 返回 | 译文在 `responseData.translatedText` |

### curl

```bash
curl "https://api.mymemory.translated.net/get?q=apple&langpair=en|de"
```

成功时大致：

```json
{
  "responseData": { "translatedText": "Apfel", "match": 1 },
  "quotaFinished": false,
  "responseStatus": 200
}
```

常用 `langpair`：

| 方向 | langpair |
|------|----------|
| 英 → 德 | `en\|de` |
| 中 → 英 | `zh-CN\|en` |
| 英 → 中 | `en\|zh-CN` |
| 日 → 英 | `ja\|en` |

### 脚本

```powershell
cd local\bilibili-translate

# apple → Apfel
.\translate.ps1 -Provider mymemory -Text "apple" -From en -To de

# 你好 → Hello
.\translate.ps1 -Provider mymemory -Text "你好" -From "zh-CN" -To en

python translate.py --provider mymemory -t "apple" --from-lang en --to de
```

---

## 说明

| | Bilibili Index | MyMemory |
|--|----------------|----------|
| 调用方式 | POST JSON | GET 查询串 |
| 语言指定 | 自然语言（「英语」「日语」） | ISO 代码 `en` / `zh-CN` / `de` |
| 长文 | 相对更合适 | 短句更稳；注意配额 |
| 隐私 | 原文发到对方服务器 | 同左 |

- **免费 / 公开**：可用性、限流、条款以对方为准；正式业务请自备备份。
- **Bilibili 请求头**：脚本已带 `User-Agent` / `Referer`；缺 UA 时可能 `412`。
- **与 TTS**：译完可交给 [Edge TTS](../edge-tts/README.md) 或 [Qwen3-TTS](../qwen3-tts/README.md)。
