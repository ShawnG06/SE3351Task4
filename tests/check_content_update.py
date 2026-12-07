"""Verify content regeneration on a temporary copy; requires texlua."""
from pathlib import Path
import json
import shutil
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
MOD = Path("3351 Project - TEB/worldmods/weve_tour")


def lua(value):
    """Encode the JSON-compatible test fixture as a Lua literal."""
    if isinstance(value, str):
        return '"' + value.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n").replace("\r", "\\r") + '"'
    if isinstance(value, dict):
        return "{" + ",".join("[" + lua(k) + "]=" + lua(v) for k, v in value.items()) + "}"
    if isinstance(value, list):
        return "{" + ",".join(lua(v) for v in value) + "}"
    if isinstance(value, (int, float)):
        return str(value)
    raise TypeError(value)


with tempfile.TemporaryDirectory() as directory:
    copy = Path(directory)
    shutil.copytree(ROOT / MOD, copy / MOD)
    shutil.copytree(ROOT / "companion", copy / "companion")
    shutil.copytree(ROOT / "tests", copy / "tests")
    source = copy / MOD / "pois.json"
    original = json.loads(source.read_text(encoding="utf-8"))
    updated = json.loads(source.read_text(encoding="utf-8"))
    marker = "Temporary staff-edit verification"
    updated["pois"][0]["description"] = marker
    source.write_text(json.dumps(updated, indent=2), encoding="utf-8")
    subprocess.run([sys.executable, str(copy / "tests/sync_companion.py")], check=True)
    subprocess.run([sys.executable, str(copy / "tests/check_content.py")], check=True)
    assert updated["pois"][1:] == original["pois"][1:]

    # Use a small Luanti API stand-in to exercise the actual config and
    # information scripts. The parsed fixture represents core.parse_json's
    # output; this does not test a running Luanti client or engine.
    fixture = lua(updated)
    runner = copy / "verify.lua"
    runner.write_text(f"""
local registered = {{}}
local rendered
weve = {{}}
core = {{
 get_modpath = function() return {lua(str(copy / MOD))} end,
 parse_json = function() return {fixture} end,
 formspec_escape = function(text) return text end,
 register_node = function(name, def) registered[name] = def end,
 show_formspec = function(_, _, form) rendered = form end
}}
local player = {{get_player_name=function() return "test" end}}
dofile({lua(str(copy / MOD / 'config.lua'))})
dofile({lua(str(copy / MOD / 'information.lua'))})
registered["weve_tour:info_p01"].on_rightclick(nil,nil,player)
assert(string.find(rendered, {lua(marker)}, 1, true))
registered["weve_tour:info_p02"].on_rightclick(nil,nil,player)
assert(string.find(rendered, {lua(original["pois"][1]["description"])}, 1, true))
assert(not string.find(rendered, {lua(marker)}, 1, true))
print("PASS: refreshed information panel uses edited POI; unrelated POI unchanged (Lua API stand-in)")
""", encoding="utf-8")
    subprocess.run(["texlua", str(runner)], check=True)
    assert json.loads((ROOT / MOD / "pois.json").read_text(encoding="utf-8")) == original
    print("PASS: source repository unchanged by isolated content-edit test")
