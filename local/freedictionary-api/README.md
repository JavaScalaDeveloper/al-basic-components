# FreeDictionaryAPI（Wiktionary 开源词典）

调用 [FreeDictionaryAPI.com](https://freedictionaryapi.com/)：基于 **英语维基词典（Wiktionary）** 的结构化数据，**免 API Key**。适合查英文单词的释义，并用 `translations=true` 拿多语对译（日/法/德等）。

数据许可：**CC BY-SA 4.0**（需注明来源；响应里带有 Wiktionary 链接）。

| 项 | 值 |
|----|-----|
| 基址 | `https://freedictionaryapi.com/api/v1/entries/{lang}/{word}` |
| 鉴权 | 无 |
| 限流 | 约 **1000 次/小时/IP**（超限 429） |
| 多语对译 | 查询参数 `translations=true`；译文在各 `sense` / `subsense` 的 `translations[]` |

与 `api.dictionaryapi.dev` 的区别：后者主要是**英英释义**；本 API 可直接带出 Wiktionary 上的**多语种译词**。

---

## 快速试一下

### 英英 + 多语译文（推荐）

```bash
curl "https://freedictionaryapi.com/api/v1/entries/en/apple?translations=true"
```

### 只要美化 JSON

```bash
curl "https://freedictionaryapi.com/api/v1/entries/en/apple?translations=true&pretty=true"
```

### 本目录脚本

```powershell
cd local\freedictionary-api

# 打印英文释义摘要 + 日/法/德对译
.\lookup.ps1 -Word apple

# 指定要过滤的语种（ISO 639-1）
.\lookup.ps1 -Word apple -Langs ja,fr,de

python lookup.py -w apple --langs ja,fr,de
```

PowerShell 里请用 `curl.exe` 或本脚本，不要直接敲 `curl`。

---

## 响应结构（要点）

顶层大致为：

```json
{
  "word": "apple",
  "entries": [ { "language": { "code": "en", "name": "English" }, "partOfSpeech": "noun", "senses": [ ... ] } ],
  "source": {
    "url": "https://en.wiktionary.org/wiki/apple",
    "license": { "name": "CC BY-SA 4.0", "url": "https://creativecommons.org/licenses/by-sa/4.0/" }
  }
}
```

对译条目形如：

```json
{
  "language": { "code": "ja", "name": "Japanese" },
  "word": "リンゴ"
}
```

`apple` 实测可筛出例如：

| 语种 | 对译示例 |
|------|----------|
| 法语 `fr` | pomme |
| 德语 `de` | Apfel |
| 日语 `ja` | 林檎 / リンゴ |

同一语种可能有多条（汉字/假名、方言等），按需去重。

路径参数 `{lang}`：查英文词用 `en`；也可用其它 ISO 码或 `all`（见[官方文档](https://freedictionaryapi.com/)）。

---

## 与其它方案对比

| 方案 | 类型 | 适合 |
|------|------|------|
| **本 API** | 开源词典（Wiktionary） | 英文词 → 多语**对译词** + 英英释义 |
| [Bilibili / MyMemory](../bilibili-translate/README.md) | 机器翻译 | 整句、整段释义翻译 |
| [api.dictionaryapi.dev](https://api.dictionaryapi.dev) | 英英词典 | 仅英文定义，无可靠多语字段 |
| FreeDict / Kaikki | 可离线开源数据 | 自建本地词典库 |

归因要求（官方）：展示数据时链回 Wiktionary；注明 FreeDictionaryAPI.com。
