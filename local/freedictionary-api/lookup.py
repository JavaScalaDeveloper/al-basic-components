"""
FreeDictionaryAPI：查英文词释义 + 多语对译（Wiktionary）。

示例：
  python lookup.py -w apple
  python lookup.py -w apple --langs ja,fr,de
"""
from __future__ import annotations

import argparse
import json
import urllib.parse
import urllib.request
from collections import OrderedDict

API = "https://freedictionaryapi.com/api/v1/entries/{lang}/{word}"


def fetch(word: str, lang: str = "en", translations: bool = True, timeout: float = 60.0) -> dict:
    path = API.format(lang=urllib.parse.quote(lang), word=urllib.parse.quote(word.lower()))
    qs = urllib.parse.urlencode({"translations": "true" if translations else "false"})
    url = f"{path}?{qs}"
    req = urllib.request.Request(
        url,
        headers={"User-Agent": "Mozilla/5.0", "Accept": "application/json"},
        method="GET",
    )
    with urllib.request.urlopen(req, timeout=timeout) as resp:
        return json.loads(resp.read().decode("utf-8"))


def iter_translations(data: dict):
    for entry in data.get("entries") or []:
        for sense in entry.get("senses") or []:
            nodes = [sense] + list(sense.get("subsenses") or [])
            for node in nodes:
                for t in node.get("translations") or []:
                    lang = t.get("language") or {}
                    if isinstance(lang, dict):
                        code = (lang.get("code") or "").lower()
                        name = lang.get("name") or code
                    else:
                        code = str(lang).lower()
                        name = str(lang)
                    word = t.get("word")
                    if word:
                        yield code, name, word


def first_definitions(data: dict, limit: int = 3) -> list[str]:
    out: list[str] = []
    for entry in data.get("entries") or []:
        pos = entry.get("partOfSpeech") or ""
        for sense in entry.get("senses") or []:
            d = sense.get("definition")
            if d:
                out.append(f"[{pos}] {d}" if pos else d)
            if len(out) >= limit:
                return out
    return out


def filter_langs(pairs, want: set[str]) -> "OrderedDict[str, list[str]]":
    grouped: OrderedDict[str, list[str]] = OrderedDict()
    for code, name, word in pairs:
        key = code or name
        if want and code not in want and name.lower() not in want:
            continue
        grouped.setdefault(key, [])
        if word not in grouped[key]:
            grouped[key].append(word)
    return grouped


def main() -> None:
    p = argparse.ArgumentParser(description="FreeDictionaryAPI 查词 + 多语对译")
    p.add_argument("-w", "--word", required=True, help="英文单词")
    p.add_argument("--lang", default="en", help="词条语言，默认 en")
    p.add_argument(
        "--langs",
        default="ja,fr,de",
        help="要展示的对译语种 ISO，逗号分隔；空=全部（可能很多）",
    )
    p.add_argument("--json", action="store_true", help="输出原始 JSON")
    args = p.parse_args()

    data = fetch(args.word, args.lang, translations=True)
    if args.json:
        print(json.dumps(data, ensure_ascii=False, indent=2))
        return

    print(f"word: {data.get('word')}")
    src = (data.get("source") or {}).get("url")
    if src:
        print(f"source: {src}")
    print("definitions:")
    for line in first_definitions(data):
        print(f"  - {line}")

    want = {x.strip().lower() for x in args.langs.split(",") if x.strip()} if args.langs else set()
    grouped = filter_langs(iter_translations(data), want)
    print("translations:")
    if not grouped:
        print("  (none for selected langs)")
    for code, words in grouped.items():
        print(f"  {code}: {', '.join(words)}")


if __name__ == "__main__":
    main()
