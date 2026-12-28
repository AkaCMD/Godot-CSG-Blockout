<div align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="res/icon_transparent.svg" />
    <img src="res/icon_transparent_light.svg" alt="CSG_Blockout Logo" width="180" />
  </picture>
  <h1>CSG_Blockout</h1>

  <p>
    <a href="README.md"><img src="https://img.shields.io/badge/Docs-English-blue?style=flat-square" alt="Docs English" /></a>
    <a href="README_CN.md"><img src="https://img.shields.io/badge/%E6%96%87%E6%A1%A3-%E7%AE%80%E4%BD%93%E4%B8%AD%E6%96%87-blue?style=flat-square" alt="文档 简体中文" /></a>
    <a href="TUTORIAL_CN.md"><img src="https://img.shields.io/badge/%E6%95%99%E7%A8%8B-%E7%AE%80%E4%BD%93%E4%B8%AD%E6%96%87-orange?style=flat-square" alt="教程 简体中文" /></a>
    <a href="ARCHITECTURE_CN.md"><img src="https://img.shields.io/badge/%E6%9E%B6%E6%9E%84-%E6%8A%80%E6%9C%AF%E5%86%85%E5%B9%95-purple?style=flat-square" alt="架构 技术内幕" /></a>
  </p>

  <p>
    <a href="https://godotengine.org"><img src="https://img.shields.io/badge/Godot-4.6%2B-478cbf?style=flat-square&logo=godotengine&logoColor=white" alt="Godot 引擎" /></a>
    <a href="https://store.godotengine.org/asset/qwqzhanqwq/csg-blockout/"><img src="https://img.shields.io/badge/Asset%20Store-CSG__Blockout-blueviolet?style=flat-square" alt="Godot Asset Store" /></a>
    <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-success?style=flat-square" alt="开源协议: MIT" /></a>
  </p>

  <p>
    <strong>做关卡原型，不是做建模。</strong><br />
    在 Godot 4.6+ 里用原生 CSG 节点搭白盒：在视口里画出房间，对照角色尺寸检查，直接试玩，再冻结成网格，而且随时能变回 CSG。
  </p>

  <img src="DocsImages/Hero.webp" alt="从空场景开始：画一个房间，挖一扇门，点试玩，从这扇门走出去" width="800" />
</div>

---

## 为什么是 CSG？

CSG（构造实体几何）用方块等图元搭墙和地板，再用差集挖出门窗。图元和切割体都保存在 Godot 场景树里，移动切割体就能调整门洞，删除切割体就能恢复墙面。

**冻结**会生成 `MeshInstance3D`，按烘焙设置生成碰撞，并把原始 CSG 保存在编辑场景里。**解冻**会恢复原来的 CSG 树。

禁用或移除插件前，可以检查场景中的资源依赖。

- **基础图元**就是原生的 `CSGBox3D`、`CSGCylinder3D` 等节点，禁用或删除插件都不受影响。
- **冻结的白盒**是原生 `MeshInstance3D`，启用碰撞时另有 `StaticBody3D`。用插件解冻后可以继续编辑 CSG。
- **楼梯、楔形、拱门和弧形墙**保留为原生 `CSGPolygon3D`；**螺旋楼梯**保留为 `CSGMesh3D`，网格随场景保存。
- **Repeater / Spreader** 的实例是实时预览，先点一下 **烘焙 (Bake)** 就会变成普通场景节点。
- **网格材质**存放在插件目录里：只禁用插件不受影响，删除插件目录则会丢失。

---

## 安装

需要 Godot 4.6 或更新版本。可以从 Godot 的 [资源商店](https://store.godotengine.org/asset/qwqzhanqwq/csg-blockout/) 安装 **CSG Blockout**，也可以下载 [GitHub Releases](https://github.com/qwqzhanqwq/Godot-CSG-Blockout/releases) 的压缩包，将插件文件夹放入项目的 `addons/` 目录。

如果使用 Git，从 **Godot 项目根目录**运行：

```bash
git clone https://github.com/qwqzhanqwq/Godot-CSG-Blockout.git addons/csg_blockout
```

确认项目中有 `res://addons/csg_blockout/plugin.cfg`，然后在 **项目 → 项目设置 → 插件** 中启用 **CSG_Blockout**。打开 3D 场景后，绘制工具会出现在视口左侧。

## 快速上手

1. **画房间。** 打开以 `Node3D` 为根节点的 3D 场景。点视口左侧的 **房间**，在地面栅格上拖出底面，松开鼠标生成房间。
2. **挖门洞。** 点左侧的 **门**，将鼠标移到墙上，确认预览位置后点击。
3. **试玩。** 保存场景，把 3D 视口中心对准房间内的地面，点顶部的 **试玩**。用 `WASD` 走过门洞，按 `F8` 结束。要从鼠标指向的位置出发，按 `Shift + A`，选 **从光标处试玩**。
4. **冻结。** 选中房间或其中一个形状，点顶部的 **冻结**。要继续修改，选中生成的网格并点 **解冻**。

想检查尺度时，在左侧添加 **角色参照**，查看胶囊体和跳跃弧线。点顶部的 **检查** 查找过陡的坡或过低的天花板，结果会列在白盒停靠面板的 **检查** 页签。

绘制工具默认完成一次后退出。开启侧栏的 **连续使用**，或双击绘制工具按钮，可以连续绘制。按 `Esc` 或右键退出。

完整步骤和界面示例见 [中文教程](TUTORIAL_CN.md)。

### 界面示意图

![Godot 3D 视口中的白盒房间，左侧是绘制工具面板，视口内打开了饼菜单，右侧检查器显示网格材质设置。](DocsImages/EditorOverview.webp)

## 功能

### 搭建
- **一笔画出**：在任意表面或地面上拖出底面，松开即完成，高度沿用你上一次用的高度。**切割** 在物体表面拖出切口并贯穿切开，切割体会放进它所画在的那棵 CSG 树（单独的一面墙会自动包进组合器）。**房间** 会生成一个空心外壳，墙厚可设。
- **门窗预设**：点墙即可挖出门洞，或按窗台高度挖出窗洞，按 `F` 切换门窗框。尺寸在项目设置里。
- **面上的箭头与输入尺寸**：选中的方块、圆柱、楼梯、房间或下面这几种形状，在朝向你的各个面上显示箭头，拖动箭头即可推拉这个面，对面保持不动。在可编辑的尺寸标注上输入精确数值。弧形墙和螺旋楼梯支持直接输入高度。房间的墙厚保持不变，门窗跟着所在的墙走。
- **栅格与吸附**：所有工具共用一套栅格（0.125–8 m），键盘微调、15° 步进旋转、落到下方表面、沿轴复制（`Ctrl + Shift + D`）。
- **工具面板与饼菜单**：视口左侧的工具面板始终显示，有带名字的工具、图元、选中物体的运算、材质和辅助工具；`Shift + A` 在光标处以饼菜单的形式打开同一套工具。双击形状会选中它所在的整棵 CSG 树。
- **楼梯与坡道**（`CSGStairs3D`）：设置总高、进深、宽度和台阶数，也可以切换成平滑坡道。台阶尺寸不舒适时会提示。
- **楔形、拱门、弧形墙和螺旋楼梯**：做坡道和屋顶的斜面块、带拱形门洞的墙段、绕中心弯曲直到闭合成圆环的墙，以及绕着中间天井盘旋的楼梯，可以只转一圈，也可以转好几圈做塔楼。拱门的门洞和弧形墙的弧度都有自己的箭头；螺旋楼梯在上一圈太低、人走不过去时会提示。
- **网格材质**：三种预设默认使用世界对齐的 1 m 网格。选择预设会设定新建形状的材质，点应用按钮可更新所选图元或房间内可编辑的图元。单个图元可在检查器的 **网格材质** 中调整主题色和对齐方式。

### 度量与试玩
- **尺寸标注**：选中的形状显示宽 × 高 × 深（米）。
- **角色参照**（`CSGPlayerReference3D`）：胶囊体、蹲伏与视线高度、可跳上的高度、冲刺跳跃弧线、最大可行走坡度，以及不用跳就能迈上的最高台阶。仅在编辑器中存在。
- **关卡检查**：标出超过可行走坡度的坡面，以及低于站立或蹲伏高度的天花板，在视口里高亮，并列在大纲面板的"检查"页签里。
- **跳跃检查与标尺**：选中两个物体判断能否跳过去，或者在任意两点间拉一把标尺。
- **语义标签**：把形状标记为墙、地面、危险区或可交互，会配上对应颜色的网格材质和游戏可读取的元数据，还能导出 SVG 图例放进设计文档。
- **从这里试玩**：以视口中心或光标处为起点运行场景，生成测试小人（WASD、跳跃、冲刺、蹲伏）。按 `V` 切换第一人称和第三人称，按 `C` 调整第三人称镜头。它能走上走下不高于 `max_step_height` 的台阶，楼梯的提示用的也是这个数。可见且未启用碰撞的 CSG 树和冻结白盒会在本次试玩临时获得碰撞。不改输入映射，不加自动加载。

### 组织
- **白盒大纲面板**（停靠面板）：只列出 CSG 树和冻结的白盒，带运算图标、显示/隐藏、隔离（solo）、锁定、筛选、编组/解组，以及 `Wall_Corridor_01` 这样的语义命名。选中工具绘制的房间后，可用 **拆分房间** 分别编辑墙、地板和已有的天花板，保留原有门窗和切口。

### 冻结与发布
- **可逆烘焙**：将 CSG 树冻结成网格，按烘焙设置生成碰撞。冻结和解冻各记为一次可撤销操作。你给冻结节点加的脚本、分组和子节点，在冻结/解冻往返中都会保留。
- **烘焙选项**：碰撞（自动、无、三角网格、逐图元原生形状、凸包）、光照贴图 UV2、遮挡体与 LOD，每个节点单独设置，支持原地**重新烘焙**。
- **默认精简导出**：导出时移除冻结节点中保存的 CSG 源数据，以及标尺、角色参照等编辑器辅助节点。
- **导出到 MeshLibrary** 供 GridMap 使用，带碰撞和预览图；再次导出会就地更新已有的库。
- **glTF 往返**：把冻结的白盒导出成 `.glb`，在 Blender 里精修后换回来，Godot 材质按名字自动对应回去。
- **非流形预警**（`CSGMesh3D`）：Godot 的 CSG 遇到不闭合的网格会静默出错，Inspector 会指出问题边。

### 程序化工具
- **Repeater**（`CSGRepeater3D`）：按网格、环形、螺旋或噪声排列副本，可随机旋转、缩放和抖动。
- **Spreader**（`CSGSpreader3D`）：在方块、球体等支持的范围内散布最多 200 个副本，可开启最小间距约束。

### 其他
- 绘制、推拉、拆分房间、冻结和解冻等编辑操作支持 Godot 的撤销和重做。
- 界面支持 7 种语言：英语、简体中文、日语、韩语、西班牙语、葡萄牙语、俄语。

---

## 快捷键

栅格、微调、旋转、落地、沿轴复制和从光标处试玩的快捷键可在 **编辑器设置 → 快捷键 → csg_blockout** 中改绑。

| 操作 | 默认 |
| :--- | :--- |
| 饼菜单 | `Shift + A`（修饰键可在项目设置里改） |
| 连续使用绘制工具 | 开启侧栏的 **连续使用**，或双击工具按钮 |
| 栅格变小 / 变大 | `[` / `]` |
| 按一个栅格步长微调 | 方向键（水平，相对视角）、`Page Up` / `Page Down`（竖直）；按住 `Shift` 为四分之一步长 |
| 旋转 15°（`Shift`：90°） | `,` / `.` |
| 落到下方表面 | `End` |
| 沿轴复制 | `Ctrl + Shift + D` |
| 推拉面 | 拖动面上的箭头 |
| 精确尺寸 | 点尺寸标注，输入数值，回车 |
| 选中整棵 CSG 树 | 双击形状 |
| 画出的方块作为独立物体 | 绘制时按住 `Shift` |
| 从光标处试玩 | 默认不占键（可自行绑定） |
| 退出工具 | `Esc` 或右键 |

在工具栏打开 **⋯ → 快捷键速查** 可以查看当前键位和鼠标操作。

---

## 性能

在 Godot 4.7.2 的 400 图元基准场景中，移动一面墙后，每个房间一棵 CSG 树的重建中位数约为 2 ms，所有图元共用一棵树时约为 30 ms。搭大关卡时，可以让每个房间或区域各用一棵 CSG 树。

同一基准中，冻结整个关卡少于 0.1 秒，冻结后启动到首帧约 38 ms，实时 CSG 树约 158–166 ms，两者在静态场景中的平均帧时间接近。测试环境和复现步骤见 [性能基准](BENCHMARKS_CN.md)。

## 参与贡献

欢迎提交问题反馈、功能建议和 Pull Request，请先阅读 [贡献指南 (CONTRIBUTING_CN.md)](CONTRIBUTING_CN.md)。版本变更见 [CHANGELOG.md](CHANGELOG.md)。

---

## 文档索引

### 简体中文
- [中文主说明文档 (README_CN.md)](README_CN.md)：定位、安装与功能。
- [教程 (TUTORIAL_CN.md)](TUTORIAL_CN.md)：从空场景到可试玩、已冻结的关卡，以及导出与程序化工具。
- [架构设计与技术内幕 (ARCHITECTURE_CN.md)](ARCHITECTURE_CN.md)：模块结构、工具与冻结的实现、属性与设置参考。
- [性能基准 (BENCHMARKS_CN.md)](BENCHMARKS_CN.md)：编辑、冻结与运行时的实测数据和可复现的基准脚本。
- [贡献指南 (CONTRIBUTING_CN.md)](CONTRIBUTING_CN.md)：如何反馈问题与提交 PR。

### English
- [Main Documentation (README.md)](README.md): Overview, installation, and features.
- [Tutorial (TUTORIAL_EN.md)](TUTORIAL_EN.md): From an empty scene to a frozen, playable level, plus the export and procedural tools.
- [Architecture & Technical Internals (ARCHITECTURE.md)](ARCHITECTURE.md): Module layout, how the tools and freezing work, and the property and settings reference.
- [Benchmarks (BENCHMARKS.md)](BENCHMARKS.md): Editing, freezing and runtime numbers, with a reproducible benchmark.
- [Changelog (CHANGELOG.md)](CHANGELOG.md): What changed in each release.
- [Contributing Guide (CONTRIBUTING.md)](CONTRIBUTING.md): How to report bugs and submit pull requests.

---

## 致谢与协议

本仓库 fork 自 qwqzhanqwq 的 Godot-CSG-Blockout，用于按我自己的关卡设计需求调整和完善功能，感谢 qwqzhanqwq 开发并开源原项目。 [上游仓库](https://github.com/qwqzhanqwq/Godot-CSG-Blockout)

- **原版概念与布局设计**：[LuckyTepot](https://github.com/LuckyTepot)（CSG Toolkit，Copyright (c) 2023）。上游 CSG_Blockout 在其基础上为 Godot 4.6+ 重写。
- **架构重构、3D 饼菜单、关卡原型工具、可逆烘焙、空间哈希网格、阵列/散布系统、楼梯与标尺、GDScript 2.0 重写**：[qwqzhanqwq](https://github.com/qwqzhanqwq)（Copyright (c) 2026）。
- **贡献者**：[SuzukaDev](https://github.com/SuzukaDev)（修复饼菜单与飞行导航冲突）。

基于 [MIT 协议](LICENSE) 开源。
