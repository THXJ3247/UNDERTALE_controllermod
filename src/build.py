# -*- coding: utf-8 -*-
"""Build UTGP data.win from baseline 0.3.2 + source scripts."""
import base64
import glob
import json
import os
import re
import shutil
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, "src")
GML = os.path.join(SRC, "gml")
GEN = os.path.join(ROOT, "build", "gen")
PATCHES = os.path.join(ROOT, "build", "patches")
BASE = os.path.join(ROOT, "work", "baseline_032")
DUMP = os.path.join(BASE, "dump", "CodeEntries")
OUT = os.path.join(ROOT, "build")
DIST = os.path.join(ROOT, "dist")
UMT = os.path.join(ROOT, "tools", "umt", "UndertaleModCli.exe")

EXTRA_FUNCTIONS = [
    "gamepad_set_vibration",
    "gamepad_get_description",
    "window_has_focus",
    "draw_set_valign",
]

# ---- pad key injection into game logic ----
# GMS1 runner quirk: keyboard_key_press(ord("Z"/"X"/"C")) only reaches
# keyboard_check_direct(), never keyboard_check()/keyboard_check_pressed(),
# so confirm/cancel/menu checks are extended with utgp_pad_*().
#
# Directions are deliberately NOT OR-patched here: keyboard_key_press(vk_up/...)
# DOES make keyboard_check(), keyboard_check_pressed() and keyboard_check_direct()
# true on the following frame (verified by logging), so injecting the direction
# already drives every direction check (including KeyPress events). OR-patching
# them as well made one press trigger twice (utgp_pad_press on frame N, the
# injected key's "pressed" edge on frame N+1) -> cursor jumped two cells.
KEY_ACT = {
    'ord("Z")': 0, "vk_enter": 0,
    'ord("X")': 1, "vk_shift": 1,
    'ord("C")': 2, "vk_control": 2,
}
KEY_RE = re.compile(
    r'keyboard_check(_pressed|_released)?\(\s*(ord\("[ZXC]"\)|vk_enter|vk_shift|vk_control)\s*\)')
HELPER = {"": "utgp_pad_held", "_pressed": "utgp_pad_press", "_released": "utgp_pad_release"}
# entries that are fully rewritten by us and must not be transformed again
NO_TRANSFORM = {"control_update", "scr_replace_buttons_pc"}


def patch_keys(text):
    def repl(m):
        suffix = m.group(1) or ""
        key = m.group(2)
        return "(%s(%s) || %s(%d))" % ("keyboard_check" + suffix, key, HELPER[suffix], KEY_ACT[key])
    return KEY_RE.sub(repl, text)


def cs_str(s):
    b64 = base64.b64encode(s.encode("utf-8")).decode("ascii")
    return 'System.Text.Encoding.UTF8.GetString(Convert.FromBase64String("%s"))' % b64


def main():
    # 1. generators
    for script in ("gen_icons.py", "patches.py"):
        r = subprocess.run([sys.executable, os.path.join(SRC, "gen", script)], cwd=ROOT)
        if r.returncode != 0:
            raise SystemExit("generator failed: " + script)

    entries = []  # (code_entry_name, source_text, origin)
    seen = set()
    # new scripts from src/gml
    for p in sorted(glob.glob(os.path.join(GML, "*.gml"))):
        name = os.path.splitext(os.path.basename(p))[0]
        entries.append(("gml_Script_" + name, open(p, encoding="utf-8").read(), name))
        seen.add("gml_Script_" + name)
    # generated scripts
    for name in ("utgp_icon_matrix", "utgp_pal_color"):
        p = os.path.join(GEN, name + ".gml")
        entries.append(("gml_Script_" + name, open(p, encoding="utf-8").read(), name))
        seen.add("gml_Script_" + name)
    # replacements (full rewritten entries from patches dir)
    for p in sorted(glob.glob(os.path.join(PATCHES, "*.gml"))):
        fn = os.path.splitext(os.path.basename(p))[0]
        if fn.startswith("gml_Object_") or fn.startswith("gml_Script_"):
            entry = fn
        else:
            entry = "gml_Script_" + fn
        txt = open(p, encoding="utf-8").read()
        if fn not in NO_TRANSFORM:
            txt = patch_keys(txt)
        entries.append((entry, txt, fn))
        seen.add(entry)
    # all remaining baseline entries: extend keyboard checks with pad state
    ntrans = 0
    for p in sorted(glob.glob(os.path.join(DUMP, "*.gml"))):
        fn = os.path.splitext(os.path.basename(p))[0]
        if fn in seen:
            continue
        txt = open(p, encoding="utf-8").read()
        if not KEY_RE.search(txt):
            continue
        entries.append((fn, patch_keys(txt), fn))
        seen.add(fn)
        ntrans += 1
    print("key-transformed dump entries:", ntrans)

    lines = []
    lines.append("using System;")
    lines.append("using System.Linq;")
    lines.append("using UndertaleModLib;")
    lines.append("using UndertaleModLib.Compiler;")
    lines.append("using UndertaleModLib.Models;")
    lines.append('var existing = Data.Functions.Select(f => f.Name?.Content ?? "").ToList();')
    for fn in EXTRA_FUNCTIONS:
        lines.append('if (!existing.Contains("%s")) { var nf = new UndertaleFunction(); nf.Name = Data.Strings.MakeString("%s"); Data.Functions.Add(nf); Console.WriteLine("added builtin %s"); }' % (fn, fn, fn))
    lines.append("var g = new CodeImportGroup(Data);")
    for name, text, origin in entries:
        lines.append('g.QueueReplace("%s", %s);' % (name, cs_str(text)))
    lines.append("g.Import();")
    lines.append('Console.WriteLine("IMPORT_OK");')
    csx_path = os.path.join(OUT, "build.csx")
    with open(csx_path, "w", encoding="utf-8") as f:
        f.write("\n".join(lines) + "\n")

    data_in = os.path.join(BASE, "data.win")
    data_out = os.path.join(OUT, "data.win")
    if os.path.exists(data_out):
        os.remove(data_out)
    r = subprocess.run([UMT, "load", data_in, "-s", csx_path, "-o", data_out, "-f"],
                       capture_output=True, text=True, encoding="utf-8", errors="replace")
    tail = [ln for ln in (r.stdout + r.stderr).splitlines() if "Writing chunk" not in ln]
    print("\n".join(tail[-40:]))
    if r.returncode != 0 or not os.path.exists(data_out):
        raise SystemExit("UMT build failed rc=%d" % r.returncode)
    print("built", data_out, os.path.getsize(data_out))

    # 2. assemble dist package (lang + icons? no icons external needed)
    pkg = os.path.join(DIST, "utgp_pkg")
    if os.path.isdir(pkg):
        shutil.rmtree(pkg)
    os.makedirs(os.path.join(pkg, "lang"))
    shutil.copyfile(data_out, os.path.join(pkg, "data.win"))
    for fn in ("lang_cn.json", "lang_en.json", "lang_ja.json", "lang_englishNameMap.json"):
        shutil.copyfile(os.path.join(BASE, "lang", fn), os.path.join(pkg, "lang", fn))
    other = json.load(open(os.path.join(BASE, "lang", "lang_other.json"), encoding="utf-8"))
    ours = json.load(open(os.path.join(SRC, "lang", "strings.json"), encoding="utf-8"))
    other.update(ours)
    with open(os.path.join(pkg, "lang", "lang_other.json"), "w", encoding="utf-8") as f:
        json.dump(other, f, ensure_ascii=False, indent=2)
    print("package assembled:", pkg)


if __name__ == "__main__":
    main()
