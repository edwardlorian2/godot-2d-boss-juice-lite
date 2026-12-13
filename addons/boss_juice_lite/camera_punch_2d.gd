@icon("res://addons/boss_juice_lite/icon.svg")
class_name CameraPunch2D
extends Camera2D
## Pixel-snapped Camera2D trauma micro-shake and subtle zoom punch for heavy 2D impacts.

@export var pixel_snap: bool = true
@export var shake_decay: float = 7.5
@export var zoom_return_speed: float = 16.0

var _base_zoom: Vector2 = Vector2.ONE
var _shake_strength: float = 0.0
var _zoom_boost: float = 0.0
var _hold_until_ms: int = 0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_base_zoom = zoom
	_rng.randomize()


func hit_punch(zoom_pct: float = 0.03, hold_sec: float = 0.09, shake_px: float = 5.0) -> void:
	_zoom_boost = maxf(_zoom_boost, zoom_pct)
	_shake_strength = maxf(_shake_strength, shake_px)
	var target_ms := Time.get_ticks_msec() + int(roundf(maxf(0.0, hold_sec) * 1000.0))
	_hold_until_ms = maxi(_hold_until_ms, target_ms)
	zoom = _base_zoom * (1.0 + _zoom_boost)


func _process(delta: float) -> void:
	if _shake_strength > 0.05:
		var ox := _rng.randf_range(-_shake_strength, _shake_strength)
		var oy := _rng.randf_range(-_shake_strength * 0.7, _shake_strength * 0.7)
		offset = Vector2(roundf(ox), roundf(oy)) if pixel_snap else Vector2(ox, oy)
		_shake_strength = maxf(0.0, _shake_strength - shake_decay * 8.0 * delta)
	else:
		offset = Vector2.ZERO

	# Real-time hold check immune to Engine.time_scale hitstop freezes!
	if Time.get_ticks_msec() < _hold_until_ms:
		zoom = _base_zoom * (1.0 + _zoom_boost)
		return

	if _zoom_boost > 0.0005:
		_zoom_boost = lerpf(_zoom_boost, 0.0, minf(1.0, zoom_return_speed * delta))
		zoom = _base_zoom * (1.0 + _zoom_boost)
	else:
		zoom = _base_zoom
