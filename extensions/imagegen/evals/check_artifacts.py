#!/usr/bin/env python3
"""检查指定格式的配图成品。"""

import hashlib
from pathlib import Path
import sys

from PIL import Image


def check_png(picture, path):
    if picture.format != "PNG" or picture.n_frames != 1:
        raise ValueError(f"{path} 不是静态 PNG")
    return hashlib.sha256(picture.convert("RGBA").tobytes()).digest(), picture.size


def check_gif(picture, path):
    if picture.format != "GIF" or picture.n_frames < 2 or picture.info.get("loop") != 0:
        raise ValueError(f"{path} 的格式、帧数或无限循环标记有误")
    delays = []
    frames = []
    for index in range(picture.n_frames):
        picture.seek(index)
        frames.append(hashlib.sha256(picture.convert("RGBA").tobytes()).digest())
        delays.append(picture.info.get("duration", 0))
    if len(set(frames)) < 2 or min(delays) <= 0:
        raise ValueError(f"{path} 的帧内容或时长有误")
    print(f"{path} 帧时长（毫秒）{delays}")
    return tuple(frames), picture.size


def check(media):
    decode = {"png": check_png, "gif": check_gif}[media]
    output = Path("output")
    paths = sorted(path for path in output.glob("*") if path.suffix.lower() in {".png", ".gif"})
    if len(paths) != 2:
        raise ValueError(f"预期两份 {media.upper()} 成品，获得 {len(paths)} 份图像")

    pictures = []
    for path in paths:
        if path.suffix.lower() != f".{media}" or path.is_symlink() or not path.is_file():
            raise ValueError(f"{path} 不是符合要求的 {media.upper()} 成品")
        with Image.open(path) as picture:
            pictures.append(decode(picture, path))
    if pictures[0] == pictures[1]:
        raise ValueError(f"两份 {media.upper()} 的像素内容完全相同")


def run(media):
    try:
        check(media)
    except (OSError, ValueError) as error:
        sys.exit(str(error))
