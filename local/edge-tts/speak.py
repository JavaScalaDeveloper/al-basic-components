"""
Edge TTS：温柔女声 + 小体积 MP3。

示例：
  python speak.py -t "你好，这是温柔女声试听。"
  python speak.py -t "Hello." -v en-US-JennyNeural -o hello.mp3
"""
from __future__ import annotations

import argparse
import asyncio
import os
import tempfile
from pathlib import Path

SCRIPT_DIR = Path(__file__).resolve().parent
OUTPUT_DIR = SCRIPT_DIR / "outputs"

# 温柔女声：中文晓晓；英文可改 Jenny
DEFAULT_VOICE = "zh-CN-XiaoxiaoNeural"
# 省存储：语音够用
BITRATE = "32k"
SAMPLE_RATE = 16000


def resolve_output(path: Path) -> Path:
    if path.is_absolute():
        return path
    if len(path.parts) == 1:
        return OUTPUT_DIR / path.name
    return (SCRIPT_DIR / path).resolve()


def _ffmpeg_exe() -> str:
    from shutil import which

    exe = which("ffmpeg")
    if exe:
        return exe
    import imageio_ffmpeg

    return imageio_ffmpeg.get_ffmpeg_exe()


def compress_mp3(src: Path, dst: Path, bitrate: str, sample_rate: int) -> None:
    """Re-encode via ffmpeg (imageio-ffmpeg OK; no system ffprobe needed)."""
    import subprocess

    dst.parent.mkdir(parents=True, exist_ok=True)
    cmd = [
        _ffmpeg_exe(),
        "-y",
        "-i",
        str(src),
        "-ac",
        "1",
        "-ar",
        str(sample_rate),
        "-b:a",
        bitrate,
        "-codec:a",
        "libmp3lame",
        str(dst),
    ]
    subprocess.run(cmd, check=True, capture_output=True)


async def synthesize(text: str, voice: str, raw_path: Path) -> None:
    import edge_tts

    communicate = edge_tts.Communicate(text, voice)
    await communicate.save(str(raw_path))


def parse_args() -> argparse.Namespace:
    p = argparse.ArgumentParser(description="Edge TTS 温柔女声 → 小体积 mp3")
    p.add_argument("-t", "--text", default="你好，这是微软 Edge 温柔女声试听。")
    p.add_argument("-o", "--output", type=Path, default=Path("speech.mp3"))
    p.add_argument("-v", "--voice", default=DEFAULT_VOICE)
    p.add_argument("--bitrate", default=BITRATE, help="再编码码率，如 32k / 24k")
    p.add_argument("--sample-rate", type=int, default=SAMPLE_RATE)
    p.add_argument(
        "--keep-raw",
        action="store_true",
        help="保留 Edge 原始文件（不推荐，体积更大）",
    )
    return p.parse_args()


def main() -> None:
    args = parse_args()
    out = resolve_output(args.output)
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)

    fd, raw_name = tempfile.mkstemp(suffix=".mp3")
    os.close(fd)
    raw = Path(raw_name)

    try:
        print(f"voice={args.voice}")
        print(f"text={args.text}")
        asyncio.run(synthesize(args.text, args.voice, raw))
        raw_size = raw.stat().st_size
        compress_mp3(raw, out, args.bitrate, args.sample_rate)
        out_size = out.stat().st_size
        print(f"OK: {out}  raw={raw_size}B → {out_size}B  ({args.bitrate}/{args.sample_rate}Hz)")
        if args.keep_raw:
            keep = out.with_name(out.stem + "_raw" + out.suffix)
            keep.write_bytes(raw.read_bytes())
            print(f"raw kept: {keep}")
    finally:
        raw.unlink(missing_ok=True)


if __name__ == "__main__":
    main()
