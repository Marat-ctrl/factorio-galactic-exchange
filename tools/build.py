"""Package the playable mod without artwork sources or local game data."""
import json
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED

root = Path(__file__).resolve().parents[1]
src = root / "mod"
art = root / "art/exchange"
meta = json.loads((src / "info.json").read_text())
package = meta["name"] + "_" + meta["version"]
out = root / "dist"
out.mkdir(exist_ok=True)
files = {p.relative_to(src).as_posix(): p for p in src.rglob("*")
         if p.suffix in {".lua", ".json", ".cfg"}}
files.update({
    "changelog.txt": src / "changelog.txt",
    "graphics/terminal.png": art / "64/terminal.png",
    "graphics/credit.png": art / "64/credit.png",
    "graphics/terminal-south.png": art / "terminal-south.png",
    "graphics/orbital-trade.png": art / "256/terminal.png",
    "thumbnail.png": art / "256/terminal.png",
})
with ZipFile(out / (package + ".zip"), "w", ZIP_DEFLATED) as archive:
    for name, path in sorted(files.items()):
        archive.write(path, package + "/" + name)
print(out / (package + ".zip"))
