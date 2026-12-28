<div align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="res/icon_transparent.svg" />
    <img src="res/icon_transparent_light.svg" alt="CSG_Blockout Logo" width="180" />
  </picture>
  <h1>CSG_Blockout</h1>

  <p>
    <a href="README.md"><img src="https://img.shields.io/badge/Docs-English-blue?style=flat-square" alt="Docs English" /></a>
    <a href="README_CN.md"><img src="https://img.shields.io/badge/%E6%96%87%E6%A1%A3-%E7%AE%80%E4%BD%93%E4%B8%AD%E6%96%87-blue?style=flat-square" alt="文档 简体中文" /></a>
    <a href="TUTORIAL_EN.md"><img src="https://img.shields.io/badge/Tutorial-English-orange?style=flat-square" alt="Tutorial English" /></a>
    <a href="ARCHITECTURE.md"><img src="https://img.shields.io/badge/Architecture-Internals-purple?style=flat-square" alt="Architecture Internals" /></a>
  </p>

  <p>
    <a href="https://godotengine.org"><img src="https://img.shields.io/badge/Godot-4.6%2B-478cbf?style=flat-square&logo=godotengine&logoColor=white" alt="Godot Engine" /></a>
    <a href="https://store.godotengine.org/asset/qwqzhanqwq/csg-blockout/"><img src="https://img.shields.io/badge/Asset%20Store-CSG__Blockout-blueviolet?style=flat-square" alt="Godot Asset Store" /></a>
    <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-success?style=flat-square" alt="License: MIT" /></a>
  </p>

  <p>
    <strong>Level prototyping, not modeling.</strong><br />
    Block out levels in Godot 4.6+ with native CSG nodes: draw rooms in the viewport, check them against your character, play them, and freeze them into meshes you can always turn back into CSG.
  </p>

  <img src="DocsImages/Hero.webp" alt="From an empty scene: draw a room, cut a door, press Play and walk out through that door" width="800" />
</div>

---

## Why CSG?

CSG (Constructive Solid Geometry) combines primitives into walls and floors and subtracts shapes to cut doors and windows. The primitives and cutters stay in Godot’s scene tree. Move a cutter to adjust an opening or delete it to restore the wall.

**Freeze** creates a `MeshInstance3D` with collision according to the bake settings and stores the original CSG in the editable scene. **Unfreeze** restores that CSG tree.

Check your scene’s dependencies before disabling or removing the plugin.

- **Primitives** are stock `CSGBox3D`, `CSGCylinder3D`, etc. Disabling or removing the plugin doesn't touch them.
- **Frozen blockout** uses a native `MeshInstance3D` and a `StaticBody3D` when collision is enabled. Use the plugin to unfreeze it for CSG editing.
- **Stairs, wedges, arches and curved walls** fall back to a plain `CSGPolygon3D` with the same shape; **spiral stairs** to a `CSGMesh3D` whose mesh is saved with the scene.
- **Repeater / Spreader** instances are live previews. Click **Bake** first and they become ordinary scene nodes.
- **Grid materials** live in the plugin folder. Disabling the plugin keeps them; deleting the folder doesn't.

---

## Installation

Requires Godot 4.6 or later. Install **CSG Blockout** from the [Godot Asset Store](https://store.godotengine.org/asset/qwqzhanqwq/csg-blockout/), or download a zip from [GitHub Releases](https://github.com/qwqzhanqwq/Godot-CSG-Blockout/releases) and place the plugin folder under your project’s `addons/` directory.

To install with Git, run this from the **Godot project root**:

```bash
git clone https://github.com/qwqzhanqwq/Godot-CSG-Blockout.git addons/csg_blockout
```

Check that `res://addons/csg_blockout/plugin.cfg` exists, then enable **CSG_Blockout** under **Project → Project Settings → Plugins**. Open a 3D scene to find the drawing tools on the left of the viewport.

## Quick Start

1. **Draw a room.** Open a 3D scene with a `Node3D` root. Click **Room** on the left of the viewport, drag a footprint on the ground grid, then release.
2. **Cut a doorway.** Click **Door**, hover over a wall to preview the opening, then click to cut it.
3. **Playtest.** Save the scene, aim the center of the 3D viewport at the floor inside the room, and click **Play** in the top toolbar. Use `WASD` to walk through the doorway and `F8` to stop. To start at the pointer, press `Shift + A` and choose **Play from Cursor**.
4. **Freeze.** Select the room or one of its shapes and click **Freeze** in the toolbar. To edit it again, select the resulting mesh and click **Unfreeze**.

To check the scale, add a **Player Reference** from the left palette to see the character capsule and jump arc. Click **Check** in the toolbar to find steep slopes or low ceilings. Results appear in the Blockout dock’s **Checks** tab.

Drawing tools exit after one result by default. Enable **Repeat** in the palette or double-click a drawing tool to keep it active. Press `Esc` or right-click to exit.

For the full workflow and screenshots, see the [tutorial](TUTORIAL_EN.md).

### Editor overview

![A blockout room in the Godot 3D editor, with the drawing palette on the left, the pie menu in the viewport and grid material settings in the Inspector.](DocsImages/EditorOverview.webp)

## Features

### Build
- **Draw in one drag**: drag a base on any surface or the ground and release; the box gets the height you used last. **Cut** drags an opening into a surface and cuts through it; the cut lands in the CSG tree it was drawn on (a lone wall is wrapped into a combiner automatically). **Room** makes a hollow shell with configurable wall thickness.
- **Doors and windows**: click a wall to cut a doorway or a window at sill height, and press `F` to toggle a frame. Sizes are in Project Settings.
- **Face arrows and typed sizes**: a selected box, cylinder, stairs, room or any of the shapes below shows an arrow on each face toward you; drag it to push or pull that face while the opposite one stays put. Click an editable dimension label to type an exact size. Curved walls and spiral stairs accept typed height. Rooms keep their wall thickness, and doors and windows move with their wall.
- **Grid and snapping**: one grid (0.125–8 m) for every tool, keyboard nudging, rotation in 15° steps, drop to the surface below, duplicate along an axis (`Ctrl + Shift + D`).
- **Tool palette and pie menu**: the palette on the left of the viewport is always there, with named tools, shapes, the operation of the selected shapes, materials and helpers. `Shift + A` opens the same tools as a pie menu at the cursor. Double-click a shape to select its whole CSG tree.
- **Stairs and ramps** (`CSGStairs3D`): set height, depth, width and step count, or switch to a smooth ramp. Warns when steps are uncomfortable.
- **Wedges, arches, curved walls and spiral stairs**: a sloped block for ramps and roofs, a wall piece with an arched opening, a wall bent around a center up to a closed ring, and stairs winding around a well, one turn or several for a tower. The arch's opening and the curve's sweep have their own arrows; spiral stairs warn when the turn above is too low to walk under.
- **Grid materials** use a world-aligned 1 m grid by default. Choose a preset for new shapes, then use the apply button to update selected primitives or the editable shapes in a selected room. In the Inspector, use **Grid Material** to set a shape’s theme color or alignment.

### Measure and test
- **Dimension labels** for selected shapes, in meters.
- **Player reference** (`CSGPlayerReference3D`): capsule, crouch and eye height, the height you can jump onto, the sprint-jump arc, the steepest walkable slope and the highest step it walks up. Editor-only.
- **Level check**: flags walkable slopes that are too steep and ceilings below standing or crouch height, highlighted in the viewport and listed in the outliner's Checks tab.
- **Jump check and ruler**: select two objects to see whether the gap is jumpable, or drag a ruler between any two points.
- **Semantic tags**: mark shapes as wall, floor, hazard or interactive. They get color-coded grid materials and metadata your game can read, and you can export an SVG legend for design docs.
- **Play From Here**: run the scene with a test character (WASD, jump, sprint, crouch) at the viewport center or the cursor. Press `V` to switch between first and third person and `C` to adjust the third-person camera. It walks up and down stairs as high as `max_step_height`, the number the stairs warn with. Visible CSG trees and frozen blockout without collision get it for the current playtest. No input map changes, no autoloads.

### Organize
- **Blockout outliner** (dock tab): only CSG trees and frozen blockout, with operation icons, show/hide, solo, lock, filter, group/ungroup, and semantic names like `Wall_Corridor_01`. Select a room created with the Room tool and use **Split Room** to edit the walls, floor and any ceiling separately while keeping existing doors, windows and cuts.

### Freeze and ship
- **Reversible bake**: freeze CSG trees into meshes with optional collision and unfreeze them back into editable CSG. Each action can be undone. Scripts, groups and children you add to a frozen node survive the round trip.
- **Bake options**: collision (automatic, none, trimesh, native shape per primitive, convex hull), lightmap UV2, occluder and LODs, per node, with an in-place **Rebake**.
- **Export cleanup** removes stored CSG source data from frozen nodes and editor helpers such as rulers and player references by default.
- **Export to MeshLibrary** for GridMap, with collision and previews; exporting again updates the library in place.
- **glTF round trip**: export frozen blockout as `.glb`, refine it in Blender, and swap the refined mesh in; your Godot materials come back by name.
- **Non-manifold warning** for `CSGMesh3D`: Godot's CSG quietly fails on meshes that aren't closed, so the Inspector points out the problem edges.

### Procedural extras
- **Repeater** (`CSGRepeater3D`): copies in grid, circle, spiral or noise patterns, with random rotation, scale and jitter.
- **Spreader** (`CSGSpreader3D`): scatter up to 200 copies using a supported shape such as a box or sphere, with optional minimum spacing.

### Everything else
- Drawing, resizing, splitting rooms, freezing and unfreezing support Godot’s undo and redo.
- Interface in 7 languages: English, Simplified Chinese, Japanese, Korean, Spanish, Portuguese and Russian.

---

## Shortcuts

Rebind grid size, nudging, rotation, drop, axis duplication and play at the cursor in **Editor Settings → Shortcuts → csg_blockout**.

| Action | Default |
| :--- | :--- |
| Pie menu | `Shift + A` (modifier set in Project Settings) |
| Keep a drawing tool on | Enable **Repeat** in the palette or double-click the tool |
| Grid smaller / bigger | `[` / `]` |
| Nudge one grid step | Arrow keys (horizontal, relative to the view), `Page Up` / `Page Down` (vertical); `Shift` for a quarter step |
| Rotate 15° (`Shift`: 90°) | `,` / `.` |
| Drop onto the surface below | `End` |
| Duplicate along an axis | `Ctrl + Shift + D` |
| Push/pull a face | Drag the arrow on the face |
| Exact size | Click a dimension label, type, `Enter` |
| Select the whole CSG tree | Double-click a shape |
| Draw a box as a separate object | Hold `Shift` while drawing |
| Play From Here at the cursor | Unbound (assign one if you like) |
| Leave a tool | `Esc` or right-click |

Open **⋯ → Shortcuts** in the toolbar to see your current bindings and mouse actions.

---

## Performance

In a 400-primitive benchmark in Godot 4.7.2, moving a wall took about 2 ms to rebuild with one CSG tree per room, versus about 30 ms with one tree for the entire level. For large levels, give each room or area its own CSG tree.

In the same benchmark, freezing the level took under 0.1 s. Time to the first frame was about 38 ms for the frozen scene and 158–166 ms for live CSG. The static scene had similar average frame times in both cases. See the [benchmark setup and reproduction steps](BENCHMARKS.md).

## Contributing

Bug reports, feature requests, and pull requests are welcome. Please read [CONTRIBUTING.md](CONTRIBUTING.md) first. Release notes are in [CHANGELOG.md](CHANGELOG.md).

---

## Documentation

### English
- [Main Documentation (README.md)](README.md): Overview, installation, and features.
- [Tutorial (TUTORIAL_EN.md)](TUTORIAL_EN.md): From an empty scene to a frozen, playable level, plus the export and procedural tools.
- [Architecture & Technical Internals (ARCHITECTURE.md)](ARCHITECTURE.md): Module layout, how the tools and freezing work, and the property and settings reference.
- [Benchmarks (BENCHMARKS.md)](BENCHMARKS.md): Editing, freezing and runtime numbers, with a reproducible benchmark.
- [Changelog (CHANGELOG.md)](CHANGELOG.md): What changed in each release.
- [Contributing Guide (CONTRIBUTING.md)](CONTRIBUTING.md): How to report bugs and submit pull requests.

### 简体中文 (Simplified Chinese)
- [中文主说明文档 (README_CN.md)](README_CN.md)：定位、安装与功能。
- [教程 (TUTORIAL_CN.md)](TUTORIAL_CN.md)：从空场景到可试玩、已冻结的关卡，以及导出与程序化工具。
- [架构设计与技术内幕 (ARCHITECTURE_CN.md)](ARCHITECTURE_CN.md)：模块结构、工具与冻结的实现、属性与设置参考。
- [性能基准 (BENCHMARKS_CN.md)](BENCHMARKS_CN.md)：编辑、冻结与运行时的实测数据和可复现的基准脚本。
- [贡献指南 (CONTRIBUTING_CN.md)](CONTRIBUTING_CN.md)：如何反馈问题与提交 PR。

---

## Credits & License

I forked qwqzhanqwq’s Godot-CSG-Blockout to adapt and improve the plugin for my own level design workflow. Thanks to qwqzhanqwq for creating and open-sourcing the original project. [Upstream repository](https://github.com/qwqzhanqwq/Godot-CSG-Blockout)

- **Original Concept & Layout Design**: [LuckyTepot](https://github.com/LuckyTepot) (CSG Toolkit, Copyright (c) 2023). The upstream CSG_Blockout began as a rewrite of that plugin for Godot 4.6+.
- **Architecture Overhaul, 3D Pie Menu, Level Prototyping Tools, Reversible Bake, Spatial Hash Grid, Array/Scatter Systems, Stairs & Ruler, GDScript 2.0 Rewrite**: [qwqzhanqwq](https://github.com/qwqzhanqwq) (Copyright (c) 2026).
- **Contributors**: [SuzukaDev](https://github.com/SuzukaDev) (pie menu fly-navigation fix).

Licensed under the [MIT License](LICENSE).
