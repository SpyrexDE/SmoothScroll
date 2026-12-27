extends SceneTree

var failures := 0
var checks := 0


func _initialize() -> void:
	call_deferred("run")


func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
	print("PASS " if condition else "FAIL ", label)


func run() -> void:
	var scroll := SmoothScrollContainer.new()
	scroll.size = Vector2(100, 100)
	scroll.speed = 200.0
	scroll.drag_with_mouse = false
	scroll.drag_with_touch = false
	scroll.handle_input = false
	scroll.scrollbar_hide_time = 2.0
	scroll.scrollbar_fade_in_time = 0.4
	scroll.scrollbar_fade_out_time = 0.8
	var content := Control.new()
	content.custom_minimum_size = Vector2(400, 400)
	scroll.add_child(content)
	root.add_child(scroll)
	await process_frame
	await process_frame
	check(scroll.input_handler.speed == 200.0, "pre-ready speed")
	check(not scroll.input_handler.drag_with_mouse, "pre-ready mouse drag")
	check(not scroll.input_handler.drag_with_touch, "pre-ready touch drag")
	check(not scroll.input_handler.handle_input, "pre-ready input-handled setting")
	check(scroll.scrollbar_animator.hide_time == 2.0, "pre-ready hide time")
	check(scroll.scrollbar_animator.fade_in_time == 0.4, "pre-ready fade-in time")
	check(scroll.scrollbar_animator.fade_out_time == 0.8, "pre-ready fade-out time")

	# Parent _ready or later runtime changes must reach existing helpers.
	scroll.speed = 50.0
	scroll.drag_with_mouse = true
	scroll.drag_with_touch = true
	scroll.handle_input = true
	scroll.scrollbar_hide_time = 6.0
	scroll.scrollbar_fade_in_time = 0.6
	scroll.scrollbar_fade_out_time = 1.2
	check(scroll.input_handler.speed == 50.0, "runtime speed")
	check(scroll.input_handler.drag_with_mouse, "runtime mouse drag")
	check(scroll.input_handler.drag_with_touch, "runtime touch drag")
	check(scroll.input_handler.handle_input, "runtime input-handled setting")
	check(scroll.scrollbar_animator.hide_time == 6.0, "runtime hide time")
	check(scroll.scrollbar_animator.fade_in_time == 0.6, "runtime fade-in time")
	check(scroll.scrollbar_animator.fade_out_time == 1.2, "runtime fade-out time")

	# The actual container input delegation uses the current property values.
	var wheel := InputEventMouseButton.new()
	wheel.button_index = MOUSE_BUTTON_WHEEL_DOWN
	wheel.factor = 1.0
	wheel.pressed = true
	scroll.velocity = Vector2.ZERO
	scroll._gui_input(wheel)
	check(is_equal_approx(scroll.velocity.y, -50.0), "new wheel speed applies")
	var mouse := InputEventMouseButton.new()
	mouse.button_index = MOUSE_BUTTON_LEFT
	mouse.pressed = true
	scroll._gui_input(mouse)
	check(scroll.input_handler.content_dragging, "new mouse drag enabled")
	mouse.pressed = false
	scroll._gui_input(mouse)
	var touch := InputEventScreenTouch.new()
	touch.pressed = true
	scroll._gui_input(touch)
	check(scroll.input_handler.content_dragging, "new touch drag enabled")
	touch.pressed = false
	scroll._gui_input(touch)

	scroll.drag_with_mouse = false
	scroll.drag_with_touch = false
	scroll.handle_input = false
	mouse.pressed = true
	scroll._gui_input(mouse)
	check(not scroll.input_handler.content_dragging, "mouse drag disabled again")
	touch.pressed = true
	scroll._gui_input(touch)
	check(not scroll.input_handler.content_dragging, "touch drag disabled again")
	check(not scroll.input_handler.handle_input, "input-handled disabled again")
	scroll.hide_scrollbar_over_time = true
	check(is_equal_approx(scroll.scrollbar_animator._hide_timer.wait_time, 6.0), "next timer uses new hide time")
	scroll.scrollbar_animator.hide_scrollbars()
	scroll.scrollbar_animator._hide_tween.pause()
	scroll.scrollbar_animator._hide_tween.custom_step(0.9)
	check(scroll.get_v_scroll_bar().modulate.a > 0.0, "hide fade uses new longer duration")
	scroll.scrollbar_animator._hide_tween.custom_step(0.35)
	check(is_zero_approx(scroll.get_v_scroll_bar().modulate.a), "hide completes")
	scroll.scrollbar_animator.show_scrollbars()
	scroll.scrollbar_animator._show_tween.pause()
	scroll.scrollbar_animator._show_tween.custom_step(0.45)
	check(scroll.get_v_scroll_bar().modulate.a < 1.0, "show fade uses new longer duration")
	scroll.scrollbar_animator._show_tween.custom_step(0.2)
	check(is_equal_approx(scroll.get_v_scroll_bar().modulate.a, 1.0), "show completes")
	scroll.free()
	print("Summary: ", checks - failures, "/", checks, " checks passed")
	quit(0 if failures == 0 else 1)
