# 署名与许可协议

本模组 UTGP（Undertale Gamepad Project，Undertale 手柄控制与汉化模组）v1.0.0

## 一、本模组的许可

本模组以 **CC BY-NC-SA 4.0（署名—非商业性使用—相同方式共享 4.0 国际）** 协议免费公开：

- **署名（BY）**：转载、分发或修改时须保留本模组与好人汉化组的署名、来源链接；
- **非商业性使用（NC）**：不得将本模组及其衍生作品用于任何商业目的；
- **相同方式共享（SA）**：若基于本模组修改或再发布，须沿用同一协议。

本模组不包含《Undertale》游戏本体。使用本模组需要自行购买并拥有 Steam 正版《Undertale》。

《Undertale》游戏及其全部内容版权归 **Toby Fox** 所有；本模组与 Toby Fox 及 Steam 官方无任何关联。

## 二、汉化底包署名

本模组的汉化部分基于 **好人汉化组** 的《Undertale》简体中文汉化补丁 **v0.3.2**：

- 汉化作者：百度贴吧 **@真是滑稽了啊**（好人汉化组）
- 原发布帖：https://tieba.baidu.com/p/8379515151
- 汉化文本与贴图采用 **CC BY-NC-SA** 协议：可免费使用、修改，须署名、不得商用、衍生作品沿用同一协议。
- 本模组在 v0.3.2 底包上所做修改：保留中文 / 英文 / 日文切换与内置字库；新增手柄设置面板的中 / 英 / 日词条（写入 `lang_other.json`）；禁用汉化包联网更新提示（`obj_modUpdateHelper`）；对手柄操作相关界面提示做适配。汉化文本与贴图本身未作商业使用或去除署名。

## 三、技术组件与参考

- **UndertaleModTool / UndertaleModLib / UTMT CLI**（UnderminersTeam）：MIT License，用于反编译、注入与重新编译 `data.win`。https://github.com/UnderminersTeam/UndertaleModTool
- **Undertale Overed**（Aftonstjarna）：MIT License，手柄输入与动态提示方案参考。https://github.com/Aftonstjarna/undertale-overed
- **ut-bilin**（QingGo）：好人汉化 v0.3.2 加载架构参考。https://github.com/QingGo/ut-bilin
- **xdelta3**：Apache License 2.0，用于应用好人汉化 0.3.2 的 xdelta 补丁（仅在构建阶段使用，未随安装器分发）。
- 图标：Xbox / PlayStation / Switch / Steam Deck / 通用 手柄图标为本项目自行绘制的 14×14 像素图标，随本模组按 CC BY-NC-SA 4.0 发布；相关商标归各自权利人所有。

## 四、分发与使用声明

- 本模组免费公开，禁止售卖、付费墙分发或捆绑商业推广。
- 安装器仅修改游戏目录下的 `data.win` 并复制 `lang\*.json` 与可选文档；首次安装前自动备份原 `data.win`、已有 `lang` 文件及存档到游戏目录 `.utgp_backup\`，可一键还原。
- 使用修改游戏文件存在风险（例如与其他模组冲突、游戏更新后失效）。请自行评估并保留备份；因使用本模组造成的任何损失，作者不承担责任。
- 若你是汉化组或原作品权利人并认为本模组有不妥之处，请联系删除或修改。

## 五、完整协议文本

CC BY-NC-SA 4.0 协议全文：https://creativecommons.org/licenses/by-nc-sa/4.0/legalcode.zh-hans

（分发本模组时请保留本文件与 `使用说明.txt`。）
