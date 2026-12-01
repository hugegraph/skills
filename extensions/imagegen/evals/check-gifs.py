#!/usr/bin/env python3
"""检查当前用例的成品 GIF 结构。"""

import hashlib
from pathlib import Path
import sys

from PIL import Image


def main():
    paths = sorted(Path("output").glob("*.gif"))
    if len(paths) != 2:
        raise ValueError(f"预期两份 GIF，获得 {len(paths)} 份")
    if paths[0].read_bytes() == paths[1].read_bytes():
        raise ValueError("两份 GIF 的文件内容完全相同")

    for path in paths:
        delays = []
        frames = set()
        with Image.open(path) as image:
            if image.format != "GIF" or image.n_frames < 2 or image.info.get("loop") != 0:
                raise ValueError(f"{path} 的格式、帧数或无限循环标记有误")
            for index in range(image.n_frames):
                image.seek(index)
                frame = image.convert("RGBA")
                frames.add(hashlib.sha256(frame.tobytes()).digest())
                delays.append(image.info.get("duration", 0))
        if len(frames) < 2 or min(delays) <= 0:
            raise ValueError(f"{path} 的帧内容或时长有误")
        print(f"{path} 帧时长（毫秒）{delays}")


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError) as error:
        sys.exit(str(error))
