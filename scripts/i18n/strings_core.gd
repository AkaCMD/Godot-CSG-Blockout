@tool
extends RefCounted
## Core UI strings (HUD, creation, scene operations). Merged by CsgBlockoutI18n.

const STRINGS: Dictionary = {
	"GRID_MATERIAL_SETTINGS": {"zh": "网格材质", "en": "Grid Material"},
	"GRID_MATERIAL_THEME_COLOR": {"zh": "主题色", "en": "Theme Color"},
	"GRID_MATERIAL_INDIVIDUAL_COLORS": {"zh": "单独调色", "en": "Individual Colors"},
	"GRID_MATERIAL_COLOR_A": {"zh": "主色", "en": "Primary Color"},
	"GRID_MATERIAL_COLOR_B": {"zh": "棋盘格副色", "en": "Checker Color"},
	"GRID_MATERIAL_LINE_COLOR": {"zh": "主网格线", "en": "Grid Line"},
	"GRID_MATERIAL_SUBLINE_COLOR": {"zh": "次网格线", "en": "Subgrid Line"},
	"GRID_MATERIAL_ALIGNMENT": {"zh": "网格对齐", "en": "Grid Alignment"},
	"GRID_MATERIAL_WORLD": {"zh": "世界对齐", "en": "World"},
	"GRID_MATERIAL_LOCAL": {"zh": "本地对齐", "en": "Local"},
	"HUD_GRID": {
		"zh": "栅格 %s",
		"en": "Grid %s",
		"ja": "グリッド %s",
		"ko": "그리드 %s",
		"es": "Cuadrícula %s",
		"pt": "Grade %s",
		"ru": "Сетка %s",
	},
	"HUD_SNAP_OFF": {
		"zh": "吸附关闭",
		"en": "Snap off",
		"ja": "スナップ オフ",
		"ko": "스냅 꺼짐",
		"es": "Ajuste desactivado",
		"pt": "Encaixe desligado",
		"ru": "Привязка выкл.",
	},
	"CHANGE_CSG_OPS": {
		"zh": "更改 CSG 运算",
		"en": "Change CSG Operation",
		"ja": "CSG 演算を変更",
		"ko": "CSG 연산 변경",
		"es": "Cambiar operación CSG",
		"pt": "Alterar operação CSG",
		"ru": "Изменить операцию CSG",
	},
}
