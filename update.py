#!/usr/bin/env python3
"""Point a formula to another release, with the checksums that the release has.

    python3 update.py <kanade|kanade-beta> <version> <release of Kanade-Cronet>

For example: python3 update.py kanade-beta 0.4.0-beta v154.0.8037.49-3
"""

from pathlib import Path
import re
import sys
from urllib.request import urlopen

name, version, cronet = sys.argv[1:]
GITHUB = "https://github.com/ShirabeNetwork"
path = Path(__file__).resolve().parent / "Formula" / f"{name}.rb"
text = path.read_text()

text = re.sub(r"(/Kanade/releases/download/v)[^/]+(/kanade-(?:client|server)-).+?(-(?:macos|linux)-)",
              rf"\g<1>{version}\g<2>{version}\g<3>", text)
old = re.search(r"/Kanade-Cronet/releases/download/([^/]+)/", text)[1]
text = text.replace(old, cronet)
text = re.sub(r"(/libcronet-)[\d.]+(-(?:macos|linux)-)",
              rf"\g<1>{cronet[1:].rpartition('-')[0]}\g<2>", text)

sums = {}
for release in [f"{GITHUB}/Kanade/releases/download/v{version}",
                f"{GITHUB}/Kanade-Cronet/releases/download/{cronet}"]:
    with urlopen(f"{release}/SHA256SUMS") as lines:
        for line in lines.read().decode().splitlines():
            digest, file = line.split()
            sums[f"{release}/{file.lstrip('*')}"] = digest

text, count = re.subn(r'url "(.+?)"(\s+)sha256 "[0-9a-f]{64}"',
                      lambda m: f'url "{m[1]}"{m[2]}sha256 "{sums[m[1]]}"', text)
assert count == 10, count
path.write_text(text)
