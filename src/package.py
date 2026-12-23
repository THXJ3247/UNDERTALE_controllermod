# -*- coding: utf-8 -*-
"""Assemble the public release package (installer + payload + docs + source zip).

Prereq: build/data.win and dist/utgp_pkg are up-to-date (run src/build.py first,
this script runs it unless --no-build is given).
"""
import hashlib
import json
import os
import shutil
import subprocess
import sys
import zipfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
VERSION = "1.0.0"
PKG_NAME = "UTGP_v" + VERSION
REL = os.path.join(ROOT, "release")
OUT = os.path.join(REL, PKG_NAME)
PRISTINE = os.path.join(ROOT, "work", "baseline_032", "data_pristine.win")
BUILT = os.path.join(ROOT, "dist", "utgp_pkg", "data.win")
LANG_SRC = os.path.join(ROOT, "dist", "utgp_pkg", "lang")
LANGS = ["lang_cn.json", "lang_en.json", "lang_ja.json", "lang_englishNameMap.json", "lang_other.json"]


def sha256(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for ch in iter(lambda: f.read(1 << 20), b""):
            h.update(ch)
    return h.hexdigest()


def md5(path):
    h = hashlib.md5()
    with open(path, "rb") as f:
        for ch in iter(lambda: f.read(1 << 20), b""):
            h.update(ch)
    return h.hexdigest()


def write_text(path, text, bom=True, crlf=False):
    if crlf:
        text = text.replace("\r\n", "\n").replace("\n", "\r\n")
    enc = "utf-8-sig" if bom else "utf-8"
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding=enc, newline="") as f:
        f.write(text)


def copy_flat(src, dst):
    os.makedirs(os.path.dirname(dst), exist_ok=True)
    shutil.copyfile(src, dst)


def zip_dir(src_dir, zip_path, arc_root=""):
    if os.path.exists(zip_path):
        os.remove(zip_path)
    with zipfile.ZipFile(zip_path, "w", zipfile.ZIP_DEFLATED, compresslevel=6) as z:
        for base, _dirs, files in os.walk(src_dir):
            for fn in sorted(files):
                full = os.path.join(base, fn)
                rel = os.path.relpath(full, src_dir)
                arc = os.path.join(arc_root, rel) if arc_root else rel
                z.write(full, arc.replace("\\", "/"))


def main():
    if "--no-build" not in sys.argv:
        r = subprocess.run([sys.executable, os.path.join(ROOT, "src", "build.py")], cwd=ROOT)
        if r.returncode != 0:
            raise SystemExit("build failed")

    if os.path.isdir(OUT):
        shutil.rmtree(OUT)
    os.makedirs(os.path.join(OUT, "payload", "lang"))
    os.makedirs(os.path.join(OUT, "payload", "docs"))

    # --- installer files ---
    bat = open(os.path.join(ROOT, "installer", "Install.bat"), encoding="utf-8").read()
    write_text(os.path.join(OUT, "Install.bat"), bat, bom=False, crlf=True)
    ps1 = open(os.path.join(ROOT, "installer", "installer.ps1"), encoding="utf-8-sig").read()
    write_text(os.path.join(OUT, "installer.ps1"), ps1, bom=True, crlf=False)

    # --- payload: data.win + lang ---
    core_dst = os.path.join(OUT, "payload", "data.win")
    copy_flat(BUILT, core_dst)
    lang_entries = []
    for fn in LANGS:
        src = os.path.join(LANG_SRC, fn)
        dst = os.path.join(OUT, "payload", "lang", fn)
        copy_flat(src, dst)
        lang_entries.append({"rel": fn, "sha256": sha256(dst)})

    # --- docs as UTF-8 BOM CRLF txt ---
    docs_src = ("使用说明.md", "署名与协议.md")
    docs_out = ("使用说明.txt", "署名与协议.txt")
    for s, d in zip(docs_src, docs_out):
        text = open(os.path.join(ROOT, "docs", s), encoding="utf-8").read()
        write_text(os.path.join(OUT, "payload", "docs", d), text, bom=True, crlf=True)
        write_text(os.path.join(OUT, d), text, bom=True, crlf=True)

    manifest = {
        "name": "UTGP",
        "version": VERSION,
        "game_exe": "UNDERTALE.exe",
        "pristine_sha256": sha256(PRISTINE),
        "pristine_md5": md5(PRISTINE),
        "core": {"rel": "data.win", "sha256": sha256(core_dst)},
        "lang": lang_entries,
        "docs": list(docs_out),
        "base": "好人汉化 v0.3.2 (CC BY-NC-SA) + UTGP m8",
    }
    write_text(os.path.join(OUT, "payload", "manifest.json"),
               json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", bom=False)

    # --- top-level README ---
    readme = """UTGP v{ver} — Undertale 手柄与汉化模组（免费公开，CC BY-NC-SA）

适用：Steam 正版 Undertale Windows 版 v1.08

一、安装
1. 关闭游戏，完整解压本发布包（不要只复制 Install.bat）。
2. 双击 Install.bat 打开图形安装器；一般会自动定位游戏目录，否则点“浏览...”
   选择 ...\\steamapps\\common\\Undertale（里面应有 UNDERTALE.exe 与 data.win）。
3. 安装器会校验 data.win 是否为干净 v1.08；不是则拒绝安装。
4. 勾选安装组件（核心模组必需；汉化语言包与说明文档可选），点“开始安装”。
5. 安装成功后从 Steam 正常启动游戏。

二、卸载 / 还原
打开 Install.bat，选择游戏目录，点“一键还原原版”。安装前的原版 data.win、
原有 lang 文件夹与存档备份保存在游戏目录 .utgp_backup\\，还原不会覆盖你后来的存档。

三、内容
- 手柄控制与游戏内自定义按键映射
- 手柄 UI 动态提示（自动 / Xbox / PlayStation / Switch / Steam Deck / 通用 / 文字）
- 手柄震动（仅受伤 / HP 归零 / 回血触发，可在设置中开关与调节强度）
- 汉化：基于好人汉化组 v0.3.2（CC BY-NC-SA），保留中/英/日切换

四、详细说明与署名
见随附的 使用说明.txt、署名与协议.txt，以及安装器 payload\\docs\\ 下的同名文件。
本模组免费公开、非商业使用，沿用 CC BY-NC-SA 协议；汉化底包版权归好人汉化组
（百度贴吧 @真是滑稽了啊）所有；Undertale 版权归 Toby Fox 所有。

版本: {ver}
data.win SHA-256: {core}
""".format(ver=VERSION, core=manifest["core"]["sha256"])
    write_text(os.path.join(OUT, "README.txt"), readme, bom=True, crlf=True)

    # --- release zip (folder contents at zip root) ---
    setup_zip = os.path.join(REL, PKG_NAME + "_安装包.zip")
    zip_dir(OUT, setup_zip)

    # --- source zip ---
    src_stage_name = PKG_NAME + "_源码"
    src_stage = os.path.join(REL, "_src_stage", src_stage_name)
    if os.path.isdir(os.path.dirname(src_stage)):
        shutil.rmtree(os.path.dirname(src_stage))
    os.makedirs(src_stage)
    for sub in ("src", "installer", "docs"):
        shutil.copytree(os.path.join(ROOT, sub), os.path.join(src_stage, sub),
                        ignore=shutil.ignore_patterns("__pycache__", "*.pyc"))
    write_text(os.path.join(src_stage, "README.md"), SOURCE_README.format(ver=VERSION), bom=False, crlf=False)
    shutil.copyfile(os.path.join(ROOT, "docs", "署名与协议.md"), os.path.join(src_stage, "LICENSE.md"))
    src_zip = os.path.join(REL, PKG_NAME + "_源码.zip")
    zip_dir(src_stage, src_zip, src_stage_name)
    shutil.rmtree(os.path.join(REL, "_src_stage"))

    print("release dir:", OUT)
    print("setup zip:", setup_zip, os.path.getsize(setup_zip))
    print("source zip:", src_zip, os.path.getsize(src_zip))
    print("core sha256:", manifest["core"]["sha256"])


SOURCE_README = """# UTGP v{ver} 源码说明

本目录是 UTGP（Undertale 手柄与汉化模组）v{ver} 的完整自研源码与构建脚本。
发布包（安装器与预编译 data.win）见同目录的“安装包.zip”。

## 目录

- `installer/`：Windows 图形安装器源码（`installer.ps1` + `Install.bat`，PowerShell 5.1 WinForms，无第三方依赖；负责哈希校验、组件选择、备份与一键还原）。
- `src/build.py`：构建脚本：`src/gml/*.gml`（新增脚本）、`src/replace/*.gml`（整段替换）、`src/gen/patches.py`（对汉化底包反编译代码打补丁）经 UndertaleModTool CLI（CodeImportGroup）编译进 `data.win`，并组装 `dist/utgp_pkg`（data.win + lang/*.json）。
- `src/gen/gen_icons.py`：生成 5 套 14×14 手柄按键图标矩阵。
- `src/gml/`：模组自身逻辑（手柄轮询 `utgp_poll`、虚拟键注入 `utgp_apply_inject`、图标风格 `utgp_build_style`、设置面板 `utgp_panel_*`、震动 `utgp_rumble_*`、HP 监控 `utgp_hp_monitor`、提示文案 `utgp_*_text` 等）。
- `src/gen/patches.py`：对汉化底包既有对象/脚本的补丁（标题/FAQ 提示、命名界面图标、设置菜单打开自绘面板、禁用了汉化更新提示等）。
- `src/lang/strings.json`：模组新增菜单文案（中/英/日），构建时合并进 `lang/lang_other.json`。
- `docs/`：使用说明与署名协议。
- `LICENSE.md`：CC BY-NC-SA 4.0 署名与非商业声明。

## 构建前置（不分发）

- Windows + Python 3（标准库即可）。
- UndertaleModTool CLI（`tools/umt/UndertaleModCli.exe` 及其依赖，MIT 协议，https://github.com/UnderminersTeam/UndertaleModTool）。
- 合法拥有的 Steam 正版 Undertale v1.08 的 `data.win`（原版）以及好人汉化组 v0.3.2 的 `0.3.2.xdelta` 与 `lang/`。
- 把原版 data.win 经 `xdelta3 -d -s <原版data.win> 0.3.2.xdelta <baseline>/data.win` 生成汉化底包，并把 UMT 反编译的代码条目放到 `<baseline>/dump/CodeEntries/`；目录结构为 `work/baseline_032/{{data.win, data_pristine.win, lang/, dump/CodeEntries/}}`。
- 以上游戏数据与汉化底包因版权原因不包含在源码包内。

## 构建

```
python src/build.py        # 生成 build/data.win 与 dist/utgp_pkg
python src/package.py      # 生成 release/ 下的安装包与源码包
```

## 许可与署名

源码以 CC BY-NC-SA 4.0 协议免费公开（署名、非商业、相同方式共享）。
汉化底包来自好人汉化组（百度贴吧 @真是滑稽了啊，https://tieba.baidu.com/p/8379515151），
其文本与贴图采用 CC BY-NC-SA；Undertale 版权归 Toby Fox 所有。
技术参考：UndertaleModTool（MIT）、Undertale Overed（MIT）、ut-bilin。详见 LICENSE.md。
"""


if __name__ == "__main__":
    main()
