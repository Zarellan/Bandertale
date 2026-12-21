extends CanvasLayer
class_name PhoneControlsScript

@export var force_mobile_preview: bool = false
@export var anchor_controls_to_screen_edges: bool = true

var isPhone: bool = true
@export var upButton: TouchScreenButton

var _mask_layer: CanvasLayer
var _left_bar: ColorRect
var _right_bar: ColorRect
var _top_bar: ColorRect
var _bottom_bar: ColorRect

var _screen_touch: CanvasItem
var _bottom_right: CanvasItem
var _screen_touch_base_pos: Vector2
var _bottom_right_base_pos: Vector2

var _side_w: float = 0.0
var _vert_h: float = 0.0
var _req_size: Vector2 = Vector2.ZERO
var _applied_canvas_shift: bool = false


func _ready() -> void:
	var using_phone: bool = DeviceCheckerUtil.IsUsingPhone() or force_mobile_preview

	if not using_phone:
		get_node("ScreenTouch").queue_free()
		get_node("BottonRight").queue_free()
		isPhone = false
		set_process(false)
		return

	isPhone = true
	layer = 100

	_screen_touch = get_node("ScreenTouch")
	_bottom_right = get_node("BottonRight")
	_screen_touch_base_pos = _screen_touch.position
	_bottom_right_base_pos = _bottom_right.position

	get_window().content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND

	if force_mobile_preview and not DeviceCheckerUtil.IsUsingPhone():
		get_window().size = Vector2i(1280, 600)

	_mask_layer = CanvasLayer.new()
	_mask_layer.layer = 50
	add_child(_mask_layer)

	_left_bar = _create_bar()
	_right_bar = _create_bar()
	_top_bar = _create_bar()
	_bottom_bar = _create_bar()

	for bar in [_left_bar, _right_bar, _top_bar, _bottom_bar]:
		_mask_layer.add_child(bar)

	get_viewport().size_changed.connect(_update_layout)
	get_tree().node_added.connect(_on_node_added)

	_update_layout()
	_constrain_existing_tree(get_tree().root)

	set_process(true)


func _process(_delta: float) -> void:
	if not isPhone:
		return

	var cam: Camera2D = get_viewport().get_camera_2d()
	var needs_shift := (cam == null) or (cam.anchor_mode == Camera2D.ANCHOR_MODE_FIXED_TOP_LEFT)

	if needs_shift:
		var xform: Transform2D = get_viewport().canvas_transform
		var target_origin := Vector2(_side_w, _vert_h)
		if not xform.origin.is_equal_approx(target_origin):
			xform.origin = target_origin
			get_viewport().canvas_transform = xform
		_applied_canvas_shift = true
	elif _applied_canvas_shift:
		# Reset transform when transitioning into a scene that has a centered Camera2D
		var xform: Transform2D = get_viewport().canvas_transform
		xform.origin = Vector2.ZERO
		get_viewport().canvas_transform = xform
		_applied_canvas_shift = false


func _create_bar() -> ColorRect:
	var bar := ColorRect.new()
	bar.color = Color.BLACK
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return bar


func _update_layout() -> void:
	if not isPhone:
		return

	var view_size: Vector2 = get_viewport().get_visible_rect().size
	var req_w: float = ProjectSettings.get_setting("display/window/size/viewport_width")
	var req_h: float = ProjectSettings.get_setting("display/window/size/viewport_height")
	_req_size = Vector2(req_w, req_h)

	_side_w = maxf(0.0, (view_size.x - req_w) * 0.5)
	_vert_h = maxf(0.0, (view_size.y - req_h) * 0.5)

	_left_bar.position = Vector2.ZERO
	_left_bar.size = Vector2(_side_w, view_size.y)

	_right_bar.position = Vector2(view_size.x - _side_w, 0.0)
	_right_bar.size = Vector2(_side_w, view_size.y)

	_top_bar.position = Vector2.ZERO
	_top_bar.size = Vector2(view_size.x, _vert_h)

	_bottom_bar.position = Vector2(0.0, view_size.y - _vert_h)
	_bottom_bar.size = Vector2(view_size.x, _vert_h)

	if anchor_controls_to_screen_edges:
		var delta_size := Vector2(
			maxf(0.0, view_size.x - req_w),
			maxf(0.0, view_size.y - req_h)
		)
		_screen_touch.position = _screen_touch_base_pos + Vector2(0.0, delta_size.y)
		_bottom_right.position = _bottom_right_base_pos + delta_size

	_constrain_existing_tree(get_tree().root)


func _on_node_added(node: Node) -> void:
	if not isPhone:
		return
	_constrain_node.call_deferred(node)


func _constrain_existing_tree(root: Node) -> void:
	for child in root.get_children():
		_constrain_node(child)
		_constrain_existing_tree(child)


func _constrain_node(node: Node) -> void:
	if not is_instance_valid(node) or not isPhone:
		return

	# 1. Center any other CanvasLayer inside the 4:3 window
	if node is CanvasLayer and node != self and node != _mask_layer:
		var cl := node as CanvasLayer
		if not cl.has_meta("_base_offset"):
			cl.set_meta("_base_offset", cl.offset)
		cl.offset = cl.get_meta("_base_offset") + Vector2(_side_w, _vert_h)

	# 2. Convert anchored root Controls (Full Rect, Center, Bottom-Right, etc.) to exact 4:3 coordinates
	var parent := node.get_parent()
	var is_screen_ui_root := (parent is CanvasLayer) or (parent == get_tree().current_scene)

	if node is Control and is_screen_ui_root:
		if node == _left_bar or node == _right_bar or node == _top_bar or node == _bottom_bar:
			return
		if node == _screen_touch or node == _bottom_right or is_ancestor_of(node):
			return

		var ctrl := node as Control
		# Skip if already converted once (prevents reparenting from corrupting position)
		if ctrl.has_meta("_phone_ui_fixed"):
			return

		var has_anchors := (
			not is_zero_approx(ctrl.anchor_left)
			or not is_zero_approx(ctrl.anchor_top)
			or not is_zero_approx(ctrl.anchor_right)
			or not is_zero_approx(ctrl.anchor_bottom)
		)

		if has_anchors:
			var left := ctrl.anchor_left * _req_size.x + ctrl.offset_left
			var top := ctrl.anchor_top * _req_size.y + ctrl.offset_top
			var right := ctrl.anchor_right * _req_size.x + ctrl.offset_right
			var bottom := ctrl.anchor_bottom * _req_size.y + ctrl.offset_bottom

			ctrl.set_meta("_phone_ui_fixed", true)
			ctrl.anchor_left = 0.0
			ctrl.anchor_top = 0.0
			ctrl.anchor_right = 0.0
			ctrl.anchor_bottom = 0.0
			ctrl.position = Vector2(left, top)
			ctrl.size = Vector2(right - left, bottom - top)


func OnOtherSoul() -> void:
	if isPhone:
		_screen_touch.action_up = "ui_up"
		_screen_touch.action_down = "ui_down"
		_screen_touch.action_right = "ui_right"
		_screen_touch.action_left = "ui_left"


func OnBlueSoul(dir: Soul.Direction) -> void:
	if isPhone:
		if dir == Soul.Direction.down or dir == Soul.Direction.up:
			_screen_touch.action_up = "empty"
			_screen_touch.action_down = "empty"
			_screen_touch.action_right = "ui_right"
			_screen_touch.action_left = "ui_left"
		else:
			_screen_touch.action_up = "ui_up"
			_screen_touch.action_down = "ui_down"
			_screen_touch.action_right = "empty"
			_screen_touch.action_left = "empty"

		match dir:
			Soul.Direction.down:
				upButton.action = "ui_up"
			Soul.Direction.up:
				upButton.action = "ui_down"
			Soul.Direction.left:
				upButton.action = "ui_right"
			Soul.Direction.right:
				upButton.action = "ui_left"

func to_game_screen_pos(viewport_pos: Vector2) -> Vector2:
	if not isPhone:
		return viewport_pos
	return viewport_pos - Vector2(_side_w, _vert_h)

func set_camera_limits(cam: Camera2D, left: int, top: int, right: int, bottom: int) -> void:
	if not is_instance_valid(cam):
		return

	cam.set_meta("_raw_4_3_limits", [left, top, right, bottom])
	cam.set_meta("_last_zoom", cam.zoom)

	if not isPhone:
		cam.limit_left = left
		cam.limit_top = top
		cam.limit_right = right
		cam.limit_bottom = bottom
		return

	var pad_x := int(round(_side_w / maxf(0.001, cam.zoom.x)))
	var pad_y := int(round(_vert_h / maxf(0.001, cam.zoom.y)))

	cam.limit_left = left - pad_x
	cam.limit_right = right + pad_x
	cam.limit_top = top - pad_y
	cam.limit_bottom = bottom + pad_y


func clear_camera_limits(cam: Camera2D) -> void:
	if not is_instance_valid(cam):
		return
	cam.remove_meta("_raw_4_3_limits")
	cam.remove_meta("_last_zoom")
	cam.limit_left = -10000000
	cam.limit_top = -10000000
	cam.limit_right = 10000000
	cam.limit_bottom = 10000000
