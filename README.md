# UTGP — Undertale Gamepad Project

《Undertale》（传说之下）v1.08 的手柄控制与汉化模组：完整手柄操作、随操作设备自动切换的按键提示图标、受伤/回血震动、游戏内键位重映射，以及基于好人汉化 v0.3.2 的简体中文汉化底包，配 Windows 图形安装器（组件多选、哈希校验、自动备份与一键还原）。

- 当前版本：**v1.0.0**
- 适用游戏：Steam 正版 Undertale v1.08（Windows）
- 协议：[CC BY-NC-SA 4.0](LICENSE.md)（署名—非商业—相同方式共享）

> 本模组不包含《Undertale》游戏本体，请自行购买并拥有正版游戏。模组与 Toby Fox 及 Steam 官方无任何关联。

## 功能

- **手柄控制**：左摇杆 / 十字键移动，A 确认、B 取消、X 打开菜单（对应键盘 Z / X / C），ui图标支持 Xbox、PlayStation、Switch、Steam Deck 与通用手柄(非Xbox手柄须通过steam或其它方式映射为Xbox手柄)。
- **动态按键提示**：提示图标随当前使用的设备（手柄 / 键盘）自动切换，也可固定为某一套图标风格；图标覆盖 Xbox / PlayStation / Switch / Steam Deck / 通用五套 14×14 像素图标。
- **震动反馈**：仅特殊事件触发——战斗中扣血、HP 归零、回血；可在面板中开关或调节强度（0–100%）。普通按键、移动、菜单操作不震动。
- **游戏内手柄设置面板**：在主菜单「设置」→「手柄设置」打开，可调整图标风格、震动开关与强度、UI 显示模式，并为确认 / 取消 / 菜单 / 方向键逐项重新映射按键（支持键盘与手柄按钮）。
- **汉化**：基于好人汉化组 v0.3.2 底包，保留中文 / 英文 / 日文切换与内置字库；补充了手柄面板的中 / 英 / 日词条；已禁用汉化包的联网更新提示。
- **安装器**：自动检测 Steam 游戏目录，校验原版 `data.win` 哈希；组件可多选（核心模组必需，汉化语言包、说明文档可选）；首次安装自动备份到游戏目录 `.utgp_backup\`，支持一键还原原版且不覆盖之后产生的存档。

## 下载与安装

1. 在 Releases 页面下载最新版本的 `UTGP_v1.0.0_安装包.zip`。
2. 将压缩包**完整解压**到一个目录（不要只复制其中的 `Install.bat`）。
3. 关闭游戏后双击 `Install.bat`，按界面提示选择组件并安装。
4. 详细说明见 [docs/使用说明.md](docs/使用说明.md)。

安装器会校验发布包内 `payload/data.win` 与语言文件的 SHA-256，并在修改游戏文件前确认游戏未在运行。如需还原原版，可再次运行 `Install.bat` 选择「一键还原原版」。

## 仓库结构

```
src/
  build.py          构建入口：把 GML 源脚本与补丁编译进 data.win，生成 dist/utgp_pkg
  package.py        组装发布包与源码压缩包（release/）
  gml/              模组 GML 脚本（轮询、虚拟键注入、图标、面板、震动、文案等）
  replace/          整段替换原游戏逻辑的 GML 文件
  gen/patches.py    对汉化底包既有代码条目的补丁
  gen/gen_icons.py  生成手柄按键图标
  lang/strings.json 面板新增文案（中 / 英 / 日）
installer/          Windows 图形安装器源码（installer.ps1 + Install.bat，PowerShell 5.1 WinForms）
docs/               使用说明、署名与协议
release/            打包产物（安装包 zip 作为 Release 附件上传，不纳入版本控制）
LICENSE.md          CC BY-NC-SA 4.0 与署名说明
```

## 从源码构建

构建需要以下**不随仓库分发**的前置内容（因版权原因请自行准备）：

- Windows + Python 3（标准库即可；生成图标需要 Pillow）
- [UndertaleModTool](https://github.com/UnderminersTeam/UndertaleModTool) CLI（`tools/umt/UndertaleModCli.exe` 及依赖，MIT）
- 合法的 Steam 正版 Undertale v1.08 `data.win`
- 好人汉化组 v0.3.2 的 xdelta 补丁与 `lang/` 文件

准备好 `work/baseline_032/{data.win, data_pristine.win, lang/, dump/CodeEntries/}` 后，在仓库根目录执行：

```
python src/build.py      # 生成 build/data.win 与 dist/utgp_pkg
python src/package.py    # 生成 release/ 下的安装包与源码包
```

## 许可与署名

- 本模组以 **CC BY-NC-SA 4.0** 协议免费公开：转载、分发或修改须署名、不得商用、衍生作品须沿用同一协议。
- 汉化底包：好人汉化组（百度贴吧 @真是滑稽了啊）v0.3.2，遵循 CC BY-NC-SA。
- 《Undertale》版权归 Toby Fox 所有。
- 技术参考：UndertaleModTool（MIT）、Undertale Overed（MIT）、ut-bilin。

完整条款与署名见 [LICENSE.md](LICENSE.md) 与 [docs/署名与协议.md](docs/署名与协议.md)。

## 免责声明

本模组免费公开，禁止售卖或付费墙分发。修改游戏文件存在风险（与其他模组冲突、游戏更新后失效等），请自行评估并保留备份；因使用本模组造成的任何损失，作者不承担责任。若你是原作品或汉化权利人不认可本模组，请联系删除或修改。
