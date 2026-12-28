class_name CSGBlockoutTestPawn
extends CharacterBody3D
## Test character spawned by "Play From Here", with first- and third-person views.
## Reads physical keys directly (no InputMap changes): WASD / arrows move, Space
## jumps, Shift sprints, Ctrl crouches, R respawns, Esc frees the mouse.
## Its numbers come from the player metrics: the jump reaches single_jump_height and
## a sprint jump on flat ground covers sprint_jump_distance, the same values the
## level ruler and checks use. On the ground it walks up steps as high as
## max_step_height (stairs warn when theirs are higher); in the air it doesn't, so jumps
## stay exactly as high as the ruler says. Runtime script: must not reference editor
## classes.

const MOUSE_SENSITIVITY: float = 0.0025
const EYE_OFFSET: float = 0.12
const ACCELERATION: float = 40.0
## How fast (m/s) the view catches up after a step, so climbing doesn't jolt it.
const STEP_CAMERA_SPEED: float = 2.5
const FIRST_PERSON_FOV: float = 75.0
const CAMERA_COLLISION_RADIUS: float = 0.15
const CAMERA_ZOOM_STEP: float = 0.5
const CAMERA_TEXT: Dictionary[String, String] = {
	"PLAY_CAMERA_FIRST": "First person",
	"PLAY_CAMERA_THIRD": "Third person",
	"PLAY_CAMERA_CONTROLS": "V switch view · C camera settings",
	"PLAY_CAMERA_ZOOM": "Scroll zoom",
	"PLAY_CAMERA_TITLE": "Third-person camera",
	"PLAY_CAMERA_DISTANCE": "Follow distance",
	"PLAY_CAMERA_HEIGHT": "Height offset",
	"PLAY_CAMERA_SHOULDER": "Shoulder offset",
	"PLAY_CAMERA_FOV": "Field of view",
	"PLAY_CAMERA_DONE": "Resume",
}

var metrics: Dictionary = {}
var spawn: Transform3D = Transform3D.IDENTITY
## False for automated runs, so the real mouse is never grabbed.
var capture_mouse: bool = true
## Localized controls line provided by the editor (runtime has no i18n tables).
var hud_text: String = ""
var camera_text: Dictionary = {}

var _camera: Camera3D
var _camera_panel: PanelContainer
var _camera_probe: PhysicsShapeQueryParameters3D
var _avatar: MeshInstance3D
var _avatar_mesh: CapsuleMesh
var _third_person: bool = false
var _camera_distance: SpinBox
var _camera_height: SpinBox
var _camera_shoulder: SpinBox
var _third_person_fov: SpinBox
var _shape: CollisionShape3D
var _capsule: CapsuleShape3D
var _hud: Label
var _gravity: float = 9.8
var _walk_speed: float = 5.0
var _sprint_speed: float = 7.0
var _jump_velocity: float = 5.0
var _height: float = 1.8
var _crouch_height: float = 1.0
var _step_height: float = 0.3
## How far the camera still trails below the eye after the last steps.
var _camera_drop: float = 0.0
## Held on a step's edge or tread by _follow_ground (counts as standing).
var _supported: bool = false
var _crouched: bool = false
var _pitch: float = 0.0

func setup(p_metrics: Dictionary, p_spawn: Transform3D) -> void:
	metrics = p_metrics
	spawn = p_spawn
	_gravity = float(ProjectSettings.get_setting("physics/3d/default_gravity", 9.8))
	_height = float(metrics.get("character_height", 1.8))
	_crouch_height = minf(float(metrics.get("crouch_height", 1.0)), _height)
	var radius: float = minf(float(metrics.get("capsule_radius", 0.35)), _height * 0.5)
	var jump_height: float = float(metrics.get("single_jump_height", 1.5))
	var jump_distance: float = float(metrics.get("sprint_jump_distance", 4.0))
	_walk_speed = float(metrics.get("walk_speed", 5.0))
	_jump_velocity = sqrt(2.0 * _gravity * jump_height)
	# Time in the air for a jump on flat ground; sprinting covers jump_distance in it.
	var airtime: float = 2.0 * _jump_velocity / _gravity
	_sprint_speed = jump_distance / airtime
	# Walking never outruns sprinting, so no jump exceeds sprint_jump_distance.
	_walk_speed = minf(_walk_speed, _sprint_speed)
	floor_max_angle = deg_to_rad(float(metrics.get("max_slope_angle", 45.0)))
	_step_height = maxf(float(metrics.get("max_step_height", 0.3)), 0.0)
	# Stays on the ground walking down anything it can walk up.
	floor_snap_length = maxf(_step_height + 0.05, 0.1)

	_capsule = CapsuleShape3D.new()
	_capsule.radius = radius
	_capsule.height = _height
	_shape = CollisionShape3D.new()
	_shape.shape = _capsule
	_shape.position.y = _height * 0.5
	add_child(_shape)

	_camera = Camera3D.new()
	_camera.position.y = _height - EYE_OFFSET
	_camera.fov = FIRST_PERSON_FOV
	_camera.near = 0.05
	add_child(_camera)

	var probe_shape: SphereShape3D = SphereShape3D.new()
	probe_shape.radius = CAMERA_COLLISION_RADIUS
	_camera_probe = PhysicsShapeQueryParameters3D.new()
	_camera_probe.shape = probe_shape
	_camera_probe.exclude = [get_rid()]

	_avatar_mesh = CapsuleMesh.new()
	_avatar_mesh.radius = radius
	_avatar_mesh.height = _height
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = Color(0.29, 0.66, 0.94)
	_avatar_mesh.material = material
	_avatar = MeshInstance3D.new()
	_avatar.mesh = _avatar_mesh
	_avatar.position = _shape.position
	_avatar.hide()
	add_child(_avatar)

	var layer: CanvasLayer = CanvasLayer.new()
	var overlay: VBoxContainer = VBoxContainer.new()
	overlay.position = Vector2(16, 12)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(overlay)
	_hud = Label.new()
	_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud.add_theme_color_override(&"font_color", Color(1, 1, 1))
	_hud.add_theme_color_override(&"font_outline_color", Color(0, 0, 0))
	_hud.add_theme_constant_override(&"outline_size", 4)
	overlay.add_child(_hud)
	_build_camera_panel(overlay)
	add_child(layer)

func _build_camera_panel(overlay: VBoxContainer) -> void:
	_camera_panel = PanelContainer.new()
	_camera_panel.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_camera_panel.hide()
	overlay.add_child(_camera_panel)
	var content: VBoxContainer = VBoxContainer.new()
	_camera_panel.add_child(content)
	var title: Label = Label.new()
	title.text = _camera_label("PLAY_CAMERA_TITLE")
	content.add_child(title)
	var grid: GridContainer = GridContainer.new()
	grid.columns = 2
	content.add_child(grid)
	_camera_distance = _add_camera_setting(grid, "PLAY_CAMERA_DISTANCE", 0.5, 15.0, 0.1, 4.0, " m")
	_camera_height = _add_camera_setting(grid, "PLAY_CAMERA_HEIGHT", -0.5, 3.0, 0.1, 0.3, " m")
	_camera_shoulder = _add_camera_setting(grid, "PLAY_CAMERA_SHOULDER", -2.0, 2.0, 0.1, 0.5, " m")
	_third_person_fov = _add_camera_setting(grid, "PLAY_CAMERA_FOV", 45.0, 110.0, 1.0, FIRST_PERSON_FOV, "°")
	var resume: Button = Button.new()
	resume.text = _camera_label("PLAY_CAMERA_DONE")
	resume.pressed.connect(_set_camera_panel_open.bind(false))
	content.add_child(resume)

func _add_camera_setting(grid: GridContainer, key: String, minimum: float, maximum: float,
		step: float, value: float, unit: String) -> SpinBox:
	var label: Label = Label.new()
	label.text = _camera_label(key)
	grid.add_child(label)
	var field: SpinBox = SpinBox.new()
	field.accessibility_name = label.text
	field.min_value = minimum
	field.max_value = maximum
	field.step = step
	field.value = value
	field.suffix = unit
	grid.add_child(field)
	return field

func _camera_label(key: String) -> String:
	return String(camera_text.get(key, CAMERA_TEXT[key]))

func _set_camera_panel_open(open: bool) -> void:
	_camera_panel.visible = open
	if open:
		_third_person = true
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif capture_mouse:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _ready() -> void:
	global_transform = spawn
	_camera.make_current()
	if capture_mouse:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func respawn() -> void:
	global_transform = spawn
	velocity = Vector3.ZERO
	_supported = false
	_pitch = 0.0
	_camera_drop = 0.0
	_camera.rotation.x = 0.0

func _input(event: InputEvent) -> void:
	if _camera_panel.visible and event is InputEventKey and event.is_pressed() and not event.is_echo():
		var key: Key = (event as InputEventKey).physical_keycode
		if key == KEY_ESCAPE or key == KEY_C:
			_set_camera_panel_open(false)
			get_viewport().set_input_as_handled()

func _unhandled_input(event: InputEvent) -> void:
	if _camera_panel.visible:
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var mm: InputEventMouseMotion = event as InputEventMouseMotion
		rotate_y(-mm.screen_relative.x * MOUSE_SENSITIVITY)
		_pitch = clampf(_pitch - mm.screen_relative.y * MOUSE_SENSITIVITY, -1.5, 1.5)
		if not _third_person:
			_camera.rotation.x = _pitch
	elif event is InputEventKey and event.is_pressed() and not event.is_echo():
		match (event as InputEventKey).physical_keycode:
			KEY_ESCAPE:
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED
			KEY_R:
				respawn()
			KEY_V:
				_third_person = not _third_person
				get_viewport().set_input_as_handled()
			KEY_C:
				_set_camera_panel_open(true)
				get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.is_pressed():
		var button: InputEventMouseButton = event as InputEventMouseButton
		if button.button_index == MOUSE_BUTTON_WHEEL_UP or button.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			if _third_person:
				var direction: float = -1.0 if button.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0
				var scroll: float = button.factor if button.factor > 0.0 else 1.0
				_camera_distance.value += direction * CAMERA_ZOOM_STEP * scroll
				get_viewport().set_input_as_handled()
		elif capture_mouse and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _physics_process(delta: float) -> void:
	var playing: bool = not _camera_panel.visible
	var input: Vector2 = Vector2.ZERO
	if playing:
		_update_crouch()
		if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
			input.y -= 1.0
		if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
			input.y += 1.0
		if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
			input.x -= 1.0
		if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
			input.x += 1.0
	_move_pawn(input, playing and Input.is_physical_key_pressed(KEY_SHIFT),
		playing and Input.is_physical_key_pressed(KEY_SPACE), delta)
	_camera_drop = move_toward(_camera_drop, 0.0, STEP_CAMERA_SPEED * delta)
	if global_position.y < spawn.origin.y - 100.0:
		respawn()
	_place_camera()
	_update_hud()

func _move_pawn(input: Vector2, sprint: bool, jump: bool, delta: float) -> void:
	var grounded: bool = is_on_floor() or _supported
	if not grounded:
		velocity.y -= _gravity * delta
	elif jump and not _crouched:
		velocity.y = _jump_velocity
	var dir: Vector3 = (global_transform.basis * Vector3(input.x, 0.0, input.y))
	dir.y = 0.0
	dir = dir.normalized()
	var speed: float = _walk_speed
	if sprint and not _crouched:
		speed = _sprint_speed
	elif _crouched:
		speed = _walk_speed * 0.5
	var target: Vector3 = dir * speed
	var accel: float = ACCELERATION if grounded else ACCELERATION * 0.25
	velocity.x = move_toward(velocity.x, target.x, accel * delta)
	velocity.z = move_toward(velocity.z, target.z, accel * delta)
	if _step_up(delta, grounded):
		_supported = true
	else:
		move_and_slide()
		_supported = _follow_ground(grounded)

func _update_crouch() -> void:
	var want: bool = Input.is_physical_key_pressed(KEY_CTRL)
	if want == _crouched:
		return
	if not want and not _can_stand():
		return
	_crouched = want
	var h: float = _crouch_height if _crouched else _height
	_capsule.height = maxf(h, _capsule.radius * 2.0)
	_shape.position.y = _capsule.height * 0.5
	_avatar_mesh.height = _capsule.height
	_avatar.position = _shape.position

func _place_camera() -> void:
	var h: float = _crouch_height if _crouched else _height
	var eye: Vector3 = Vector3.UP * (h - EYE_OFFSET - _camera_drop)
	_camera.rotation.x = _pitch
	if not _third_person:
		_camera.position = eye
		_camera.fov = FIRST_PERSON_FOV
		_avatar.hide()
		return

	var offset: Vector3 = Vector3(_camera_shoulder.value, 0.0, _camera_distance.value).rotated(Vector3.RIGHT, _pitch)
	offset.y += _camera_height.value
	# Sweep the full offset from the eye, including the shoulder and height offsets.
	# cast_motion ignores initial overlaps, so retract if the eye is already obstructed.
	_camera_probe.transform = Transform3D(Basis.IDENTITY, to_global(eye))
	_camera_probe.motion = global_transform.basis * offset
	_camera_probe.collision_mask = collision_mask
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var fraction: float = 0.0
	if space.intersect_shape(_camera_probe, 1).is_empty():
		fraction = space.cast_motion(_camera_probe)[0]
	_camera.position = eye + offset * fraction
	_camera.fov = _third_person_fov.value
	_avatar.visible = offset.length() * fraction > _capsule.radius + CAMERA_COLLISION_RADIUS

## Walks up a step: on the ground, when this frame's move runs into something too
## steep to walk on, looks for a walkable tread just past the contact no higher than
## max_step_height, lifts the pawn onto it and makes the move there. A capsule rests
## on a step's edge first, so climbing one takes a few frames at walking speed.
## Returns true when it moved the pawn (instead of move_and_slide).
func _step_up(delta: float, grounded: bool) -> bool:
	if _step_height <= 0.0 or not grounded or velocity.y > 0.0:
		return false
	var motion: Vector3 = Vector3(velocity.x, 0.0, velocity.z) * delta
	if motion.length() < 0.0001:
		return false
	var from: Transform3D = global_transform
	var blocked: KinematicCollision3D = KinematicCollision3D.new()
	if not test_move(from, motion, blocked) or blocked.get_normal().angle_to(Vector3.UP) <= floor_max_angle:
		return false
	var probe: Vector3 = blocked.get_position() + motion.normalized() * 0.05
	var tread: Dictionary = _walkable_hit(Vector3(probe.x, from.origin.y + _step_height + 0.05, probe.z), Vector3(probe.x, from.origin.y, probe.z))
	if tread.is_empty():
		return false
	var rise: float = (tread["position"] as Vector3).y - from.origin.y
	if rise <= 0.001 or rise > _step_height:
		return false
	var lift: Vector3 = Vector3.UP * (rise + 0.01)
	if test_move(from, lift):
		return false
	var raised: Transform3D = from.translated(lift)
	if test_move(raised, motion):
		return false
	var ahead: Transform3D = raised.translated(motion)
	var landing: KinematicCollision3D = KinematicCollision3D.new()
	if not test_move(ahead, -lift, landing):
		return false
	var landed: Vector3 = ahead.origin + landing.get_travel()
	_camera_drop = minf(_camera_drop + landed.y - from.origin.y, _step_height)
	global_position = landed
	return true

## Walks down steps on the ground: rounding a step's edge, the capsule touches it at a
## slope too steep to count as floor, so Godot's floor snap lets go and the pawn would
## hop down every step. After walking (not jumping) off something, when a walkable
## surface lies at most max_step_height below its center, settles it down onto the
## edge or tread instead. Returns true when it holds the pawn that way.
func _follow_ground(was_grounded: bool) -> bool:
	if is_on_floor() or not was_grounded or velocity.y > 0.0 or _step_height <= 0.0:
		return false
	var feet: Vector3 = global_position
	if _walkable_hit(feet + Vector3.UP * 0.05, feet + Vector3.DOWN * (_step_height + 0.05)).is_empty():
		return false
	var settle: KinematicCollision3D = KinematicCollision3D.new()
	if not test_move(global_transform, Vector3.DOWN * (_step_height + 0.05), settle):
		return false
	global_position += settle.get_travel()
	velocity.y = 0.0
	return true

## Ray hit on a surface the pawn can stand on, or {}.
func _walkable_hit(from: Vector3, to: Vector3) -> Dictionary:
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(from, to, collision_mask, [get_rid()])
	var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty() or (hit["normal"] as Vector3).angle_to(Vector3.UP) > floor_max_angle:
		return {}
	return hit

## True when nothing blocks standing up from a crouch.
func _can_stand() -> bool:
	var params: PhysicsShapeQueryParameters3D = PhysicsShapeQueryParameters3D.new()
	var tall: CapsuleShape3D = CapsuleShape3D.new()
	tall.radius = _capsule.radius * 0.9
	tall.height = _height
	params.shape = tall
	params.transform = Transform3D(Basis.IDENTITY, global_position + Vector3(0, _height * 0.5 + 0.02, 0))
	params.exclude = [get_rid()]
	return get_world_3d().direct_space_state.intersect_shape(params, 1).is_empty()

func _update_hud() -> void:
	var flat: Vector2 = Vector2(velocity.x, velocity.z)
	var controls: String = hud_text if not hud_text.is_empty() else "WASD move · Space jump · Shift sprint · Ctrl crouch · R respawn · Esc mouse · F8 stop"
	var view: String = _camera_label("PLAY_CAMERA_THIRD" if _third_person else "PLAY_CAMERA_FIRST")
	var camera_controls: String = _camera_label("PLAY_CAMERA_CONTROLS")
	if _third_person:
		camera_controls += " · " + _camera_label("PLAY_CAMERA_ZOOM")
	_hud.text = "CSG Blockout · Play From Here\n%s\n%s · %s\n%.1f m/s%s" % [
		controls, view, camera_controls, flat.length(), "  (crouched)" if _crouched else "",
	]
