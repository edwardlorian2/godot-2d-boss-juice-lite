class_name AtlasUVSafeSprite
extends Sprite2D

# Auto-syncs Sprite2D hframes/vframes into atlas_uv_safe_outline_hitflash.gdshader
# and provides a clean combo-safe trigger_hit_flash() immune to Engine.time_scale hitstop.
# License: CC0 1.0 Public Domain (Edward Lorian)

var _flash_token: int = 0

func _ready() -> void:
    sync_atlas_grid()

func sync_atlas_grid() -> void:
    var mat := material as ShaderMaterial
    if mat:
        mat.set_shader_parameter("hframes", max(1, hframes))
        mat.set_shader_parameter("vframes", max(1, vframes))

func trigger_hit_flash(duration_sec: float = 0.09, color: Color = Color.WHITE) -> void:
    var mat := material as ShaderMaterial
    if not mat:
        return
    _flash_token += 1
    var my_token := _flash_token
    mat.set_shader_parameter("flash_color", color)
    mat.set_shader_parameter("hit_flash", 1.0)
    await get_tree().create_timer(duration_sec, true, false, true).timeout
    if my_token == _flash_token and is_instance_valid(self):
        mat.set_shader_parameter("hit_flash", 0.0)
