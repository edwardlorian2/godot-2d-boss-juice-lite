@icon("res://addons/boss_juice_lite/icon.svg")
class_name BossJuiceSprite
extends Node
## Drop this as a child under any Sprite2D or AnimatedSprite2D for 1-line hit_flash(), squash_stretch(), rage_glow() & pixel_dissolve()!

const SHADER_FLASH := preload("res://addons/boss_juice_lite/shaders/boss_hit_flash_outline.gdshader")
const SHADER_DISSOLVE := preload("res://addons/boss_juice_lite/shaders/boss_pixel_dissolve.gdshader")

@export var outline_width: float = 1.0
@export var outline_color: Color = Color(0.06, 0.04, 0.14, 1.0)

var _target: CanvasItem
var _flash_mat: ShaderMaterial
var _dissolve_mat: ShaderMaterial
var _base_scale: Vector2 = Vector2.ONE
var _squash_tw: Tween
var _dissolve_tw: Tween
var _flash_id: int = 0


func _ready() -> void:
	if get_parent() is CanvasItem:
		_target = get_parent() as CanvasItem
		if _target is Node2D:
			_base_scale = (_target as Node2D).scale
		_flash_mat = ShaderMaterial.new()
		_flash_mat.shader = SHADER_FLASH
		_flash_mat.set_shader_parameter("outline_width", outline_width)
		_flash_mat.set_shader_parameter("outline_color", outline_color)
		_dissolve_mat = ShaderMaterial.new()
		_dissolve_mat.shader = SHADER_DISSOLVE
		_target.material = _flash_mat


func hit_flash(duration_sec: float = 0.09, color: Color = Color.WHITE) -> void:
	if not is_instance_valid(_target):
		return
	_flash_id += 1
	var my_id := _flash_id
	_target.material = _flash_mat
	_flash_mat.set_shader_parameter("flash_color", color)
	_flash_mat.set_shader_parameter("hit_flash", 1.0)
	await get_tree().create_timer(duration_sec, true, false, true).timeout
	if is_instance_valid(_target) and my_id == _flash_id:
		_flash_mat.set_shader_parameter("hit_flash", 0.0)


func set_rage_glow(amount: float, color: Color = Color(1.0, 0.28, 0.22, 1.0)) -> void:
	if not is_instance_valid(_target):
		return
	_target.material = _flash_mat
	_flash_mat.set_shader_parameter("rage_color", color)
	_flash_mat.set_shader_parameter("rage_glow", clampf(amount, 0.0, 1.0))


func play_squash_stretch(sx: float = 1.24, sy: float = 0.78, recover_sec: float = 0.14) -> void:
	if not (_target is Node2D):
		return
	var n2d := _target as Node2D
	if _squash_tw == null or not _squash_tw.is_running():
		_base_scale = n2d.scale
	else:
		_squash_tw.kill()
	n2d.scale = Vector2(_base_scale.x * sx, _base_scale.y * sy)
	_squash_tw = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_squash_tw.tween_property(n2d, "scale", _base_scale, recover_sec)


func play_pixel_dissolve(duration_sec: float = 0.65, hot: Color = Color(1.0, 0.94, 0.45), burn: Color = Color(1.0, 0.32, 0.08)) -> void:
	if not is_instance_valid(_target):
		return
	if _dissolve_tw and _dissolve_tw.is_running():
		_dissolve_tw.kill()
	_dissolve_mat.set_shader_parameter("hot_color", hot)
	_dissolve_mat.set_shader_parameter("burn_color", burn)
	_dissolve_mat.set_shader_parameter("progress", 0.0)
	_target.material = _dissolve_mat
	_dissolve_tw = create_tween()
	_dissolve_tw.tween_method(func(v: float) -> void: _dissolve_mat.set_shader_parameter("progress", v), 0.0, 1.0, duration_sec)


func reset_effects() -> void:
	_flash_id += 1
	if _dissolve_tw and _dissolve_tw.is_running():
		_dissolve_tw.kill()
	if _squash_tw and _squash_tw.is_running():
		_squash_tw.kill()
	if is_instance_valid(_target):
		_target.material = _flash_mat
		_flash_mat.set_shader_parameter("hit_flash", 0.0)
		_flash_mat.set_shader_parameter("rage_glow", 0.0)
		_dissolve_mat.set_shader_parameter("progress", 0.0)
		if _target is Node2D:
			(_target as Node2D).scale = _base_scale
