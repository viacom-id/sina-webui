"""Prepare branded static assets in an external copy of the 0.14.0 frontend."""

from base64 import b64encode
from hashlib import sha256
import json
from pathlib import Path
import sys

from PIL import Image, ImageOps

frontend, master, landing, staged_landing = map(Path, sys.argv[1:])
expected = "f069d4ee037ddd55924e0db17d0a12b5c5aea1ef71e6e29eae1f42a9c035e667"
if sha256(master.read_bytes()).hexdigest() != expected:
    raise SystemExit("SINA logo checksum mismatch")
source = Image.open(master).convert("RGBA")
static = frontend / "static"

for name, size, inset in (
    ("favicon.png", 192, 4),
    ("favicon-96x96.png", 96, 2),
    ("logo.png", 512, 12),
    ("splash.png", 512, 12),
    ("splash-dark.png", 512, 12),
    ("apple-touch-icon.png", 180, 12),
    ("web-app-manifest-192x192.png", 192, 24),
    ("web-app-manifest-512x512.png", 512, 64),
):
    image = ImageOps.contain(source, (size - inset * 2,) * 2, Image.Resampling.LANCZOS)
    square = Image.new("RGBA", (size, size))
    square.alpha_composite(image, ((size - image.width) // 2, (size - image.height) // 2))
    square.save(static / name)

with Image.open(static / "favicon-96x96.png") as icon:
    icon.save(static / "favicon.ico", sizes=[(16, 16), (32, 32), (48, 48)])
png_data = b64encode((static / "favicon-96x96.png").read_bytes()).decode("ascii")
(static / "favicon.svg").write_text(
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 96 96">'
    f'<image width="96" height="96" href="data:image/png;base64,{png_data}"/></svg>\n'
)
manifest_path = static / "site.webmanifest"
manifest = json.loads(manifest_path.read_text())
manifest.update(name="SINA", short_name="SINA")
manifest_path.write_text(json.dumps(manifest, indent=2) + "\n")

index = frontend / "index.html"
html = index.read_text()
if html.count("<title>Open WebUI</title>") != 1 or "data-sina-welcome-route" not in html:
    raise SystemExit("Unexpected frontend entry page")
index.write_text(html.replace("<title>Open WebUI</title>", "<title>SINA</title>"))
(static / "custom.css").write_text("/* The native SINA icon is served directly. */\n")

html = landing.read_text()
attribution = "    <small>Open WebUI</small>\n"
if html.count(attribution) != 1:
    raise SystemExit("Unexpected SINA landing page")
staged_landing.write_text(html.replace(attribution, ""))
