@tool
class_name CsgBlockoutToolManager
extends RefCounted
## Routes 3D viewport input to the active modal tool, then to passive tools, and
## draws the shared HUD on the viewport overlay: the tool chip at the top center
## (what the active tool wants next, and Esc), the status line below it, and the grid
## badge in the bottom left. Modal tools are one-shot: they end after one result
## unless started locked (double-click their button).

signal tool_state_changed(tool_id: StringName, repeating: bool)

const PASS: int = EditorPlugin.AFTER_GUI_INPUT_PASS
const STOP: int = EditorPlugin.AFTER_GUI_INPUT_STOP
const RMB_CLICK_SLOP: float = 4.0
const BASE_FONT_SIZE: int = 13
const BASE_PADDING: float = 6.0

static var current: CsgBlockoutToolManager

var plugin: EditorPlugin
var active: CsgBlockoutTool
## The active tool stays after finishing a result (started with a double-click).
var locked: bool = false
## Passive tools in drawing order, and in input order (higher priority first).
var passives: Array[CsgBlockoutTool] = []
var _input_passives: Array[CsgBlockoutTool] = []
var _priorities: Dictionary = {}
var _modal_tools: Dictionary = {}
## Camera and mouse position of the viewport that received the last event.
var camera: Camera3D
var mouse_pos: Vector2 = Vector2.ZERO
var has_mouse: bool = false

var _rmb_down_pos: Vector2 = Vector2.ZERO
var _rmb_moved: bool = false
## Clickable HUD areas per camera: [{"rect": Rect2, "call": Callable}], and the area
## the HUD covers (clicks there never reach the tools underneath).
var _hotspots: Dictionary = {}
var _hud_rects: Dictionary = {}
var _swallow_release: bool = false

func _init(p_plugin: EditorPlugin) -> void:
	plugin = p_plugin
	current = self

static func refresh_all() -> void:
	if current != null:
		current.refresh()

## `input_priority`: passives with a higher value see input first (e.g. labels drawn on
## top of handles must win the click).
func add_passive(tool: CsgBlockoutTool, input_priority: int = 0) -> void:
	tool.manager = self
	passives.append(tool)
	_priorities[tool] = input_priority
	_input_passives = passives.duplicate()
	_input_passives.sort_custom(func(a: CsgBlockoutTool, b: CsgBlockoutTool) -> bool:
		return int(_priorities[a]) > int(_priorities[b]) or (int(_priorities[a]) == int(_priorities[b]) and passives.find(a) < passives.find(b)))

## Registers a modal tool so passive tools (hotkeys) can start it by id.
func register_tool(tool_id: StringName, tool: CsgBlockoutTool) -> void:
	tool.manager = self
	_modal_tools[tool_id] = tool

func get_tool(tool_id: StringName) -> CsgBlockoutTool:
	return _modal_tools.get(tool_id)

func activate(tool: CsgBlockoutTool, p_locked: bool = false) -> void:
	if active == tool:
		set_locked(p_locked)
		return
	if active != null:
		var previous: CsgBlockoutTool = active
		active = null
		previous.deactivate()
	tool.manager = self
	active = tool
	locked = p_locked
	tool.activate()
	tool_state_changed.emit(tool.get_id(), locked)
	refresh()

func deactivate(tool: CsgBlockoutTool = null) -> void:
	if active == null or (tool != null and tool != active):
		return
	var previous: CsgBlockoutTool = active
	active = null
	locked = false
	previous.deactivate()
	tool_state_changed.emit(&"", false)
	refresh()

## A tool produced its result: it ends, unless locked.
func finish(tool: CsgBlockoutTool) -> void:
	if tool != active:
		return
	if locked:
		tool.activate()
		refresh()
	else:
		deactivate(tool)

func set_locked(value: bool) -> void:
	locked = value and active != null
	tool_state_changed.emit(active.get_id() if active != null else &"", locked)
	refresh()

func is_active(tool_id: StringName) -> bool:
	return active != null and active.get_id() == tool_id

func refresh() -> void:
	if plugin != null:
		plugin.update_overlays()

## Converts an event position to the SubViewport pixel space used by camera rays
## (differs when the viewport renders at half resolution).
func ray_pos(pos: Vector2) -> Vector2:
	if camera == null:
		return pos
	var container: SubViewportContainer = camera.get_viewport().get_parent() as SubViewportContainer
	if container != null and container.stretch_shrink > 1:
		return pos / float(container.stretch_shrink)
	return pos

## Position of a viewport-local point in the editor's root window.
func to_global(pos: Vector2) -> Vector2:
	if camera == null:
		return pos
	var container: Control = camera.get_viewport().get_parent() as Control
	return container.get_global_rect().position + pos if container != null else pos

func cast(pos: Vector2, exclude: Array = [], use_plane: bool = true, plane_height: float = 0.0) -> CsgBlockoutRaycast.Hit:
	if camera == null:
		return CsgBlockoutRaycast.Hit.new()
	return CsgBlockoutRaycast.cast(camera, ray_pos(pos), exclude, use_plane, plane_height)

## Selects what's under `pos` (the primitive whose surface was clicked), or nothing.
func select_at(pos: Vector2) -> void:
	var hit: CsgBlockoutRaycast.Hit = cast(pos, [], false)
	var selection: EditorSelection = EditorInterface.get_selection()
	selection.clear()
	if not hit.is_valid():
		return
	var target: Node = hit.collider
	if hit.collider is CSGShape3D and hit.shape != null:
		target = hit.shape
	if target != null:
		selection.add_node(target)

func handle_input(cam: Camera3D, event: InputEvent) -> int:
	camera = cam
	if event is InputEventMouse:
		mouse_pos = (event as InputEventMouse).position
		has_mouse = true
	# Right mouse belongs to Godot's freelook; a click without movement cancels the tool.
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_RIGHT:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed:
			_rmb_down_pos = mb.position
			_rmb_moved = false
		elif not _rmb_moved and active != null:
			active.cancel()
			refresh()
		return PASS
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		if event is InputEventMouseMotion and (event as InputEventMouseMotion).position.distance_to(_rmb_down_pos) > RMB_CLICK_SLOP:
			_rmb_moved = true
		return PASS
	if _hud_input(cam, event):
		return STOP
	if active != null:
		if event is InputEventKey and event.is_pressed() and (event as InputEventKey).keycode == KEY_ESCAPE:
			active.cancel()
			refresh()
			return STOP
		var r: int = active.input(cam, event)
		if r != PASS:
			refresh()
			return r
	for tool: CsgBlockoutTool in _input_passives:
		var r: int = tool.input(cam, event)
		if r != PASS:
			refresh()
			return r
	return PASS

## Clicks on the HUD (Esc key, toggles, the status action) are handled here and never
## reach the tools below.
func _hud_input(cam: Camera3D, event: InputEvent) -> bool:
	if not (event is InputEventMouseButton) or (event as InputEventMouseButton).button_index != MOUSE_BUTTON_LEFT:
		return false
	var mb: InputEventMouseButton = event as InputEventMouseButton
	if not mb.pressed:
		if _swallow_release:
			_swallow_release = false
			return true
		return false
	var key: int = cam.get_instance_id() if cam != null else 0
	for spot: Dictionary in _hotspots.get(key, []):
		if (spot["rect"] as Rect2).has_point(mb.position):
			_swallow_release = true
			(spot["call"] as Callable).call()
			refresh()
			return true
	for rect: Rect2 in _hud_rects.get(key, []):
		if rect.has_point(mb.position):
			_swallow_release = true
			return true
	return false

func draw_overlay(overlay: Control) -> void:
	var cam: Camera3D = _camera_for_overlay(overlay)
	if cam == null:
		cam = camera
	for tool: CsgBlockoutTool in passives:
		tool.draw_overlay(overlay, cam)
	if active != null:
		active.draw_overlay(overlay, cam)
	_draw_hud(overlay, cam)

## The editor overlay sits next to the SubViewportContainer that renders its camera.
func _camera_for_overlay(overlay: Control) -> Camera3D:
	var parent: Node = overlay.get_parent()
	if parent == null:
		return null
	for child: Node in parent.get_children():
		if child is SubViewportContainer:
			for sub: Node in child.get_children():
				if sub is SubViewport:
					return (sub as SubViewport).get_camera_3d()
	return null

func _show_grid_badge() -> bool:
	if active != null:
		return true
	for n: Node in EditorInterface.get_selection().get_selected_nodes():
		if n is CSGShape3D:
			return true
	return false

func _draw_hud(overlay: Control, cam: Camera3D) -> void:
	var key: int = cam.get_instance_id() if cam != null else 0
	var spots: Array[Dictionary] = []
	var rects: Array[Rect2] = []
	var scale: float = EditorInterface.get_editor_scale()
	var font: Font = overlay.get_theme_font(&"font", &"Label")
	var font_size: int = int(round(BASE_FONT_SIZE * scale))
	var pad: float = BASE_PADDING * scale
	if _show_grid_badge():
		var grid: CsgBlockoutGrid = CsgBlockoutGrid.get_grid()
		var text: String = CsgBlockoutI18n.tf("HUD_GRID", [grid.label()])
		if not grid.snap_enabled:
			text += " · " + CsgBlockoutI18n.t("HUD_SNAP_OFF")
		text = _fit(font, text, font_size, overlay.size.x - 4.0 * pad)
		if not text.is_empty():
			draw_label(overlay, font, font_size, Vector2(pad * 2.0, overlay.size.y - pad * 2.0), text)
	var y: float = 10.0 * scale
	if active != null:
		var chip: Dictionary = active.chip()
		if not chip.is_empty():
			var rect: Rect2 = _draw_chip(overlay, chip, y, spots, scale)
			rects.append(rect)
			y = rect.end.y + 6.0 * scale
	if y < overlay.size.y and CsgBlockoutStatus.is_visible():
		rects.append(_draw_status(overlay, y, spots))
	_hotspots[key] = spots
	_hud_rects[key] = rects

## Measures and wraps chip items before drawing so the buttons and their hit areas
## share the same rectangles. Keep Esc with the title when the chip needs rows.
func _draw_chip(overlay: Control, chip: Dictionary, y: float, spots: Array[Dictionary], s: float) -> Rect2:
	var theme: Theme = EditorInterface.get_editor_theme()
	var font: Font = overlay.get_theme_font(&"font", &"Label")
	var bold: Font = theme.get_font(&"bold", &"EditorFonts") if theme != null and theme.has_font(&"bold", &"EditorFonts") else font
	var key_size: int = int(round(12.0 * s))
	var palette := CsgBlockoutUiTheme.new(overlay)
	var accent: Color = chip.get("accent", palette.accent)
	var margin: float = minf(8.0 * s, overlay.size.x * 0.04)
	var pad_x: float = minf(12.0 * s, overlay.size.x * 0.07)
	var pad_y: float = 5.0 * s
	var gap: float = 8.0 * s
	var available: float = overlay.size.x - 2.0 * (margin + pad_x)
	if available < 1.0:
		return Rect2()

	var step_color: Color = CsgBlockoutUiTheme.readable_on(palette.warning, palette.surface, palette.text) if chip.get("warn", false) else palette.text
	var title: Dictionary = _hud_item(bold, int(round(15.0 * s)), chip.get("title", ""), palette.text)
	var step: Dictionary = _hud_item(font, int(round(14.0 * s)), chip.get("step", ""), step_color)
	var items: Array[Dictionary] = [title, step]
	var tags: Array = chip.get("tags", [])
	if locked:
		tags = tags + [{"label": CsgBlockoutI18n.t("TAG_LOCKED"), "on": true, "toggle": func() -> void: set_locked(false)}]
	for tag: Dictionary in tags:
		var on: bool = tag.get("on", false)
		var color: Color = CsgBlockoutUiTheme.readable_on(palette.accent, palette.surface, palette.text) if on else palette.text
		items.append(_hud_item(font, key_size, tag.get("label", ""), color, tag.get("key", ""), tag.get("toggle", Callable()), on))
	var cancel: Callable = active.cancel if active != null else Callable()
	items.append(_hud_item(font, key_size, CsgBlockoutI18n.t("KEY_EXIT"), palette.text, "Esc", cancel))
	var full_width: float = gap * (items.size() - 1)
	for item: Dictionary in items:
		_measure_hud_item(item, available, bold, key_size, s)
		full_width += (item["size"] as Vector2).x
	if full_width > available:
		var exit: Dictionary = _hud_item(font, key_size, "", palette.text, "Esc", cancel)
		_measure_hud_item(exit, available, bold, key_size, s)
		items.pop_back()
		items.insert(1, exit)

	var row: Array[Dictionary] = []
	var rows: Array[Array] = []
	var row_width: float = 0.0
	var width: float = 0.0
	for item: Dictionary in items:
		var item_width: float = (item["size"] as Vector2).x
		if not row.is_empty() and row_width + gap + item_width > available:
			rows.append(row)
			width = maxf(width, row_width)
			row = []
			row_width = 0.0
		row_width += item_width if row.is_empty() else gap + item_width
		row.append(item)
	rows.append(row)
	width = maxf(width, row_width) + 2.0 * pad_x

	var row_gap: float = 2.0 * s
	var height: float = 2.0 * pad_y + row_gap * (rows.size() - 1)
	var row_heights: Array[float] = []
	for line: Array in rows:
		var line_height: float = 0.0
		for item: Dictionary in line:
			line_height = maxf(line_height, (item["size"] as Vector2).y)
		row_heights.append(line_height)
		height += line_height

	var rect := Rect2((overlay.size.x - width) * 0.5, y, width, height)
	overlay.draw_style_box(CsgBlockoutUiTheme.panel(palette.surface, palette.border, s), rect)
	overlay.draw_rect(Rect2(rect.position + Vector2(0.0, pad_y), Vector2(minf(4.0 * s, pad_x), height - 2.0 * pad_y)), accent)
	var top: float = y + pad_y
	for row_index: int in rows.size():
		var left: float = rect.position.x + pad_x
		var mid: float = top + row_heights[row_index] * 0.5
		for item: Dictionary in rows[row_index]:
			var size: Vector2 = item["size"]
			var bounds := Rect2(left, mid - size.y * 0.5, size.x, size.y)
			_draw_hud_item(overlay, item, bounds, bold, key_size, s, palette, spots)
			left = bounds.end.x + gap
		top += row_heights[row_index] + row_gap
	return rect

func _hud_item(font: Font, size: int, label: String, color: Color, key: String = "", action: Callable = Callable(), on: bool = false) -> Dictionary:
	return {"font": font, "font_size": size, "label": label, "color": color, "key": key, "action": action, "on": on}

func _measure_hud_item(item: Dictionary, available: float, bold: Font, key_size: int, s: float) -> void:
	var label: String = item["label"]
	var font: Font = item["font"]
	var key: String = item["key"]
	var font_size: int = item["font_size"]
	var clickable: bool = (item["action"] as Callable).is_valid()
	var pad: float = minf(4.0 * s, available * 0.1) if clickable else 0.0
	var key_width: float = 0.0
	if not key.is_empty():
		key_width = _keycap_width(bold, key, key_size, s)
		var label_room: float = 0.0 if label.is_empty() else 5.0 * s + font_size
		if key_width + label_room > available - 2.0 * pad:
			if label.is_empty():
				label = key
			key = ""
			key_width = 0.0
		elif not label.is_empty():
			key_width += 5.0 * s
	var text_width: float = minf(available - 2.0 * pad - key_width, font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x)
	var paragraph := TextParagraph.new()
	paragraph.break_flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
	if not label.is_empty():
		paragraph.width = text_width
		paragraph.add_string(label, font, font_size)
	var height: float = paragraph.get_size().y
	if not key.is_empty():
		height = maxf(height, bold.get_height(key_size) + 4.0 * s)
	if clickable:
		height = maxf(height + 4.0 * s, 26.0 * s)
	item["key"] = key
	item["key_width"] = key_width
	item["pad"] = pad
	item["paragraph"] = paragraph
	item["size"] = Vector2(text_width + key_width + 2.0 * pad, height)

func _draw_hud_item(overlay: Control, item: Dictionary, rect: Rect2, bold: Font, key_size: int, s: float, palette: CsgBlockoutUiTheme, spots: Array[Dictionary]) -> void:
	var action: Callable = item["action"]
	if action.is_valid():
		var bg: Color = palette.surface.lerp(palette.text, 0.06)
		overlay.draw_style_box(CsgBlockoutUiTheme.panel(bg, palette.border, s, 4.0, 0.0), rect)
		var visible: Rect2 = rect.intersection(Rect2(Vector2.ZERO, overlay.size))
		if visible.has_area():
			spots.append({"rect": visible, "call": action})
	var mid: Vector2 = Vector2(rect.position.x + float(item["pad"]), rect.get_center().y)
	var key: String = item["key"]
	if not key.is_empty():
		_draw_keycap(overlay, bold, key, mid, key_size, s, palette, item["on"])
	var paragraph: TextParagraph = item["paragraph"]
	paragraph.draw(overlay.get_canvas_item(), mid + Vector2(item["key_width"], -paragraph.get_size().y * 0.5), item["color"])

func _draw_status(overlay: Control, y: float, spots: Array[Dictionary]) -> Rect2:
	var s: float = EditorInterface.get_editor_scale()
	var font: Font = overlay.get_theme_font(&"font", &"Label")
	var palette := CsgBlockoutUiTheme.new(overlay)
	var size: int = int(round(14 * s))
	var icon: String = "⚠" if CsgBlockoutStatus.warning else "✓"
	var icon_color: Color = palette.warning if CsgBlockoutStatus.warning else palette.success
	var text: String = CsgBlockoutStatus.text
	var action_text: String = CsgBlockoutStatus.action_label
	var pad_x: float = minf(12.0 * s, overlay.size.x * 0.07)
	var pad_y: float = 6.0 * s
	var margin: float = minf(8.0 * s, overlay.size.x * 0.04)
	var available: float = overlay.size.x - 2.0 * (margin + pad_x)
	var icon_w: float = font.get_string_size(icon, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x + 8.0 * s
	if icon_w > available:
		return Rect2()
	available -= icon_w
	var action_gap: float = 8.0 * s
	action_text = _fit(font, action_text, size, available - action_gap)
	var action_w: float = font.get_string_size(action_text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	if not action_text.is_empty():
		action_w += action_gap
	# Long messages (paths, node lists) are cut to fit the viewport.
	text = _fit(font, text, size, available - action_w)
	var text_w: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var height: float = font.get_height(size) + pad_y * 2.0
	var width: float = 2.0 * pad_x + icon_w + text_w + action_w
	var rect := Rect2((overlay.size.x - width) * 0.5, y, width, height)
	overlay.draw_style_box(CsgBlockoutUiTheme.panel(palette.surface, palette.border, s), rect)
	var baseline: float = y + (height + font.get_ascent(size) - font.get_descent(size)) * 0.5
	var x: float = rect.position.x + pad_x
	overlay.draw_string(font, Vector2(x, baseline), icon, HORIZONTAL_ALIGNMENT_LEFT, -1, size, CsgBlockoutUiTheme.readable_on(icon_color, palette.surface, palette.text))
	x += icon_w
	overlay.draw_string(font, Vector2(x, baseline), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, palette.text)
	x += text_w
	if not action_text.is_empty():
		overlay.draw_string(font, Vector2(x + action_gap, baseline), action_text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, CsgBlockoutUiTheme.readable_on(palette.accent, palette.surface, palette.text))
		spots.append({"rect": Rect2(x, y, action_w + pad_x, height), "call": CsgBlockoutStatus.trigger})
	return rect

## Gives keyboard focus to the 3D viewport of `camera` (or the first one) and returns
## it: Godot's viewport surface, the focusable sibling of the SubViewportContainer.
static func focus_viewport(camera: Camera3D = null) -> Control:
	var vp: Viewport = camera.get_viewport() if is_instance_valid(camera) else EditorInterface.get_editor_viewport_3d(0)
	var container: Control = vp.get_parent() as Control if vp != null else null
	if container == null or container.get_parent() == null:
		return null
	for child: Node in container.get_parent().get_children():
		if child is Control and child != container and (child as Control).focus_mode == Control.FOCUS_ALL:
			(child as Control).grab_focus()
			return child as Control
	return null

## `text`, shortened with "…" until it fits in `max_width`.
static func _fit(font: Font, text: String, size: int, max_width: float) -> String:
	if max_width <= 0.0:
		return ""
	if font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x <= max_width:
		return text
	if font.get_string_size("…", HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > max_width:
		return ""
	var lo: int = 0
	var hi: int = text.length()
	while lo < hi:
		var mid: int = (lo + hi + 1) / 2
		if font.get_string_size(text.left(mid) + "…", HORIZONTAL_ALIGNMENT_LEFT, -1, size).x <= max_width:
			lo = mid
		else:
			hi = mid - 1
	return text.left(lo) + "…"

func _keycap_width(bold: Font, key: String, size: int, s: float) -> float:
	return bold.get_string_size(key, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x + 12.0 * s

func _draw_keycap(overlay: Control, bold: Font, key: String, left_mid: Vector2, size: int, s: float, palette: CsgBlockoutUiTheme, on: bool) -> Rect2:
	var w: float = _keycap_width(bold, key, size, s)
	var h: float = bold.get_height(size) + 4.0 * s
	var rect: Rect2 = Rect2(left_mid.x, left_mid.y - h * 0.5, w, h)
	var bg: Color = Color(palette.accent, 1.0) if on else palette.surface.lerp(palette.text, 0.1)
	var fg: Color = CsgBlockoutUiTheme.readable_on(palette.text, bg)
	overlay.draw_style_box(CsgBlockoutUiTheme.panel(bg, palette.border, s, 4.0, 0.0), rect)
	var baseline: float = left_mid.y + (bold.get_ascent(size) - bold.get_descent(size)) * 0.5
	overlay.draw_string(bold, Vector2(left_mid.x + 6.0 * s, baseline), key, HORIZONTAL_ALIGNMENT_LEFT, -1, size, fg)
	return rect

## Text with a themed backdrop; `pos` is the left end of the baseline.
static func draw_label(overlay: Control, font: Font, font_size: int, pos: Vector2, text: String, accent: bool = false) -> Rect2:
	var scale: float = EditorInterface.get_editor_scale()
	var pad: Vector2 = Vector2(6.0, 3.0) * scale
	var size: Vector2 = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	var rect: Rect2 = Rect2(pos + Vector2(-pad.x, -font.get_ascent(font_size) - pad.y), size + pad * 2.0)
	var palette := CsgBlockoutUiTheme.new(overlay)
	var bg: Color = palette.surface.lerp(palette.accent, 0.15) if accent else palette.surface
	overlay.draw_style_box(CsgBlockoutUiTheme.panel(bg, palette.border, scale, 4.0, 0.0), rect)
	overlay.draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, CsgBlockoutUiTheme.readable_on(palette.text, bg))
	return rect
