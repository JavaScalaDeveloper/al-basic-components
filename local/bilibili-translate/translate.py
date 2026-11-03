"""
免费在线翻译：Bilibili Index（默认）或 MyMemory。

示例：
  python translate.py -t "你好，世界。"
  python translate.py -t "Hello, world." --to 中文
  python translate.py --provider mymemory -t "apple" --from-lang en --to de
"""
from __future__ import annotations

import argparse
import json
import urllib.parse
import urllib.request

BILI_URL = "https://index-translate.bilibili.com/v1/chat/completions"
BILI_MODEL = "Index-Translate-35B-A3B"
MYMEMORY_URL = "https://api.mymemory.translated.net/get"

# 中文名 → MyMemory ISO（仅 --provider mymemory 且 --to/--from-lang 用中文时）
LANG_ALIAS = {
    "英语": "en",
    "英文": "en",
    "english": "en",
    "中文": "zh-CN",
    "汉语": "zh-CN",
    "chinese": "zh-CN",
    "日语": "ja",
    "日文": "ja",
    "japanese": "ja",
    "德语": "de",
    "德文": "de",
    "german": "de",
    "法语": "fr",
    "韩语": "ko",
    "韩文": "ko",
}


def _norm_lang(code: str) -> str:
    key = code.strip()
    return LANG_ALIAS.get(key, LANG_ALIAS.get(key.lower(), key))


def translate_bilibili(text: str, target: str = "英语", timeout: float = 60.0) -> str:
    body = {
        "model": BILI_MODEL,
        "messages": [
            {
                "role": "user",
                "content": f"请将以下文本翻译为{target}，直接输出翻译结果。\n\n{text}",
            }
        ],
    }
    req = urllib.request.Request(
        BILI_URL,
        data=json.dumps(body, ensure_ascii=False).encode("utf-8"),
        headers={
            "Content-Type": "application/json",
            "User-Agent": "Mozilla/5.0",
            "Referer": "https://www.bilibili.com/",
            "Accept": "application/json",
        },
        method="POST",
    )
    with urllib.request.urlopen(req, timeout=timeout) as resp:
        data = json.loads(resp.read().decode("utf-8"))
    return data["choices"][0]["message"]["content"].strip()


def translate_mymemory(
    text: str,
    source: str = "en",
    target: str = "de",
    timeout: float = 60.0,
) -> str:
    src = _norm_lang(source)
    tgt = _norm_lang(target)
    qs = urllib.parse.urlencode({"q": text, "langpair": f"{src}|{tgt}"})
    url = f"{MYMEMORY_URL}?{qs}"
    req = urllib.request.Request(
        url,
        headers={"User-Agent": "Mozilla/5.0", "Accept": "application/json"},
        method="GET",
    )
    with urllib.request.urlopen(req, timeout=timeout) as resp:
        data = json.loads(resp.read().decode("utf-8"))
    if int(data.get("responseStatus", 0)) != 200:
        raise RuntimeError(f"MyMemory error: {data.get('responseDetails') or data}")
    if data.get("quotaFinished"):
        raise RuntimeError("MyMemory free quota finished for today")
    return str(data["responseData"]["translatedText"]).strip()


def main() -> None:
    p = argparse.ArgumentParser(description="Bilibili / MyMemory 在线翻译")
    p.add_argument("-t", "--text", required=True, help="待翻译文本")
    p.add_argument(
        "--provider",
        choices=("bilibili", "mymemory"),
        default="bilibili",
        help="翻译后端",
    )
    p.add_argument(
        "--to",
        default=None,
        help="目标：Bilibili 用自然语言（默认英语）；MyMemory 用 ISO（默认 de）",
    )
    p.add_argument(
        "--from-lang",
        default="en",
        help="仅 MyMemory：源语言 ISO，如 en / zh-CN（默认 en）",
    )
    args = p.parse_args()

    if args.provider == "mymemory":
        target = args.to or "de"
        print(translate_mymemory(args.text, args.from_lang, target))
    else:
        target = args.to or "英语"
        print(translate_bilibili(args.text, target))


if __name__ == "__main__":
    main()
