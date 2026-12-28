@tool
class_name CsgBlockoutMaterialInspector
extends EditorInspectorPlugin

const GRID_SHADER: Shader = preload("../../res/shaders/grid_triplanar.gdshader")

func _can_handle(object: Object) -> bool:
	return object is CSGShape3D

func _parse_property(_object: Object, _type: Variant.Type, property: String, _hint: PropertyHint, _hint_string: String, _usage: int, _wide: bool) -> bool:
	if property == "material":
		add_property_editor(property, GridEditor.new(), true, CsgBlockoutI18n.t("GRID_MATERIAL_SETTINGS"))
	return false


class GridEditor extends EditorProperty:
	const PALETTE: Dictionary[StringName, String] = {
		&"color_a": "GRID_MATERIAL_COLOR_A",
		&"color_b": "GRID_MATERIAL_COLOR_B",
		&"grid_color": "GRID_MATERIAL_LINE_COLOR",
		&"sub_grid_color": "GRID_MATERIAL_SUBLINE_COLOR",
	}
	const CONTRAST: Dictionary[StringName, float] = {
		&"color_a": 0.0,
		&"color_b": 0.14,
		&"grid_color": 0.70,
		&"sub_grid_color": 0.42,
	}

	var _fields: VBoxContainer = VBoxContainer.new()
	var _theme_color: ColorPickerButton = ColorPickerButton.new()
	var _colors: Dictionary[StringName, ColorPickerButton] = {}
	var _alignment: OptionButton = OptionButton.new()

	func _init() -> void:
		add_child(_fields)
		set_bottom_editor(_fields)
		_add_color_row(_fields, "GRID_MATERIAL_THEME_COLOR", _theme_color, _change_theme, false)
		_add_row(_fields, "GRID_MATERIAL_ALIGNMENT", _alignment)
		_alignment.add_item(CsgBlockoutI18n.t("GRID_MATERIAL_WORLD"))
		_alignment.add_item(CsgBlockoutI18n.t("GRID_MATERIAL_LOCAL"))
		_alignment.item_selected.connect(func(index: int) -> void: _change_parameter(index == 0, &"world_aligned"))

		var individual: FoldableContainer = FoldableContainer.new()
		individual.title = CsgBlockoutI18n.t("GRID_MATERIAL_INDIVIDUAL_COLORS")
		individual.folded = true
		_fields.add_child(individual)
		var rows: VBoxContainer = VBoxContainer.new()
		individual.add_child(rows)
		for parameter: StringName in PALETTE:
			var picker: ColorPickerButton = ColorPickerButton.new()
			_colors[parameter] = picker
			var is_line: bool = parameter == &"grid_color" or parameter == &"sub_grid_color"
			_add_color_row(rows, PALETTE[parameter], picker, _change_parameter.bind(parameter), is_line)

	func _add_color_row(parent: VBoxContainer, label_key: String, picker: ColorPickerButton, on_changed: Callable, edit_alpha: bool) -> void:
		_add_row(parent, label_key, picker)
		picker.edit_alpha = edit_alpha
		picker.get_picker().deferred_mode = true
		picker.color_changed.connect(on_changed)

	func _add_row(parent: VBoxContainer, label_key: String, control: Control) -> void:
		var row: HBoxContainer = HBoxContainer.new()
		var label: Label = Label.new()
		label.text = CsgBlockoutI18n.t(label_key)
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(label)
		row.add_child(control)
		control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		control.tooltip_text = label.text
		parent.add_child(row)
		add_focusable(control)

	func _material() -> ShaderMaterial:
		var material: ShaderMaterial = get_edited_object().get(&"material") as ShaderMaterial
		return material if material != null and material.shader == GRID_SHADER else null

	func _parameter(material: ShaderMaterial, parameter: StringName) -> Variant:
		var value: Variant = material.get_shader_parameter(parameter)
		if value == null:
			return RenderingServer.shader_get_parameter_default(GRID_SHADER.get_rid(), parameter)
		return value

	func _update_property() -> void:
		var material: ShaderMaterial = _material()
		visible = material != null
		if material == null:
			return
		_theme_color.color = _parameter(material, &"color_a")
		for parameter: StringName in _colors:
			_colors[parameter].color = _parameter(material, parameter)
		_alignment.select(0 if _parameter(material, &"world_aligned") else 1)

	func _set_read_only(read_only: bool) -> void:
		_theme_color.disabled = read_only
		for picker: ColorPickerButton in _colors.values():
			picker.disabled = read_only
		_alignment.disabled = read_only

	func _change_theme(color: Color) -> void:
		var material: ShaderMaterial = _material()
		if is_read_only() or material == null or _parameter(material, &"color_a") == color:
			return
		var copy: ShaderMaterial = material.duplicate() as ShaderMaterial
		# Light grid lines keep a dark theme legible, as in the dark preset.
		var contrast_color: Color = Color.BLACK if color.srgb_to_linear().get_luminance() >= 0.18 else Color.WHITE
		for parameter: StringName in CONTRAST:
			var shade: Color = color.lerp(contrast_color, CONTRAST[parameter])
			var previous: Color = _parameter(material, parameter)
			copy.set_shader_parameter(parameter, Color(shade, previous.a))
		_apply_material(copy)

	func _change_parameter(value: Variant, parameter: StringName) -> void:
		var material: ShaderMaterial = _material()
		if is_read_only() or material == null or _parameter(material, parameter) == value:
			return
		# Shared presets and duplicated nodes both become independent on edit.
		var copy: ShaderMaterial = material.duplicate() as ShaderMaterial
		copy.set_shader_parameter(parameter, value)
		if parameter == &"world_aligned":
			copy.set_shader_parameter(&"box_uv_aligned", not value and get_edited_object() is CSGBox3D)
		_apply_material(copy)

	func _apply_material(copy: ShaderMaterial) -> void:
		var action: CsgBlockoutSceneOps.Action = CsgBlockoutSceneOps.Action.new(CsgBlockoutI18n.t("GRID_MATERIAL_SETTINGS"))
		action.set_property(get_edited_object(), &"material", copy)
		action.commit()
