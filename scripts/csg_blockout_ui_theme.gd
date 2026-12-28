@tool
class_name CsgBlockoutUiTheme
extends RefCounted
## Viewport surfaces use the editor palette with an opaque background over geometry.

var surface: Color
var text: Color
var muted: Color
var accent: Color
var warning: Color
var success: Color
var border: Color

func _init(control: Control) -> void:
	surface = control.get_theme_color(&"base_color", &"Editor") if control.has_theme_color(&"base_color", &"Editor") else Color(0.13, 0.15, 0.18)
	surface.a = 1.0
	text = readable_on(control.get_theme_color(&"font_color", &"Label"), surface)
	muted = readable_on(text.lerp(surface, 0.22), surface, text)
	accent = control.get_theme_color(&"accent_color", &"Editor") if control.has_theme_color(&"accent_color", &"Editor") else Color(0.44, 0.73, 0.98)
	warning = control.get_theme_color(&"warning_color", &"Editor") if control.has_theme_color(&"warning_color", &"Editor") else Color(1.0, 0.72, 0.3)
	success = control.get_theme_color(&"success_color", &"Editor") if control.has_theme_color(&"success_color", &"Editor") else Color(0.45, 0.85, 0.55)
	border = surface.lerp(text, 0.24)

static func readable_on(preferred: Color, background: Color, fallback: Color = Color.TRANSPARENT) -> Color:
	var bg_luma: float = background.srgb_to_linear().get_luminance()
	for color: Color in [preferred, fallback]:
		var fg_luma: float = color.srgb_to_linear().get_luminance()
		if color.a == 1.0 and (maxf(bg_luma, fg_luma) + 0.05) / (minf(bg_luma, fg_luma) + 0.05) >= 4.5:
			return color
	return Color.BLACK if bg_luma > 0.179 else Color.WHITE

static func panel(bg: Color, outline: Color, scale: float, radius: float = 7.0, shadow: float = 3.0) -> StyleBoxFlat:
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = bg
	box.border_color = outline
	box.set_border_width_all(maxi(1, int(round(scale))))
	box.set_corner_radius_all(int(round(radius * scale)))
	box.shadow_color = Color(0.0, 0.0, 0.0, 0.24 * bg.a)
	box.shadow_size = int(round(shadow * scale))
	return box

## White command SVGs follow the same foreground states as button labels.
static func tint_command_icon(button: Button) -> void:
	var update: Callable = _update_icon_tint.bind(button)
	button.theme_changed.connect(update, CONNECT_DEFERRED)
	update.call()

static func _update_icon_tint(button: Button) -> void:
	for state: String in ["", "_hover", "_pressed", "_hover_pressed", "_focus", "_disabled"]:
		var icon_color: StringName = "icon" + ("_normal" if state.is_empty() else state) + "_color"
		var text_color: Color = button.get_theme_color("font" + state + "_color")
		if not button.has_theme_color_override(icon_color) or button.get_theme_color(icon_color) != text_color:
			button.add_theme_color_override(icon_color, text_color)
