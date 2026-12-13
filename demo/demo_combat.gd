extends Node2D
## Interactive zero-asset Godot 4 Combat Feel Playground (press F5 to run and screen-record real 60fps footage!).
## Controls:
##   [SPACE] Strike Boss (with Sword Slash Arc, Floating Damage, Knockback)
##   [J]     Toggle JUICE ON (90ms Hitstop + Hit Flash + Squash + Camera Punch) vs OFF (0ms raw)
##   [R]     Toggle Phase-2 Boss Rage Pulse
##   [D]     Play Zero-Blur Bayer 4x4 Pixel Dissolve
##   [F]     Reset Boss & HP

@onready var hitstop: HitstopManager = $HitstopManager
@onready var cam: CameraPunch2D = $CameraPunch2D
@onready var hero_sprite: Sprite2D = $HeroSprite
@onready var boss_sprite: Sprite2D = $BossSprite
@onready var juice: BossJuiceSprite = $BossSprite/BossJuiceSprite
@onready var slash_sprite: Sprite2D = $SlashSprite
@onready var mode_label: Label = $UI/ModeLabel
@onready var hp_bar_fill: ColorRect = $UI/BossHPBg/BossHPFill
@onready var hp_lag_fill: ColorRect = $UI/BossHPBg/BossHPLag
@onready var dmg_label: Label = $UI/DmgLabel

var _juice_enabled: bool = true
var _rage_on: bool = false
var _boss_hp: float = 100.0
var _boss_home: Vector2 = Vector2(405, 195)
var _hero_home: Vector2 = Vector2(235, 205)
var _reset_gen: int = 0
var _attack_tw: Tween
var _slash_tw: Tween
var _dmg_tw: Tween
var _kb_tw: Tween
var _lag_tw: Tween


func _ready() -> void:
	hero_sprite.texture = _build_knight_tex()
	hero_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	boss_sprite.texture = _build_boss_tex()
	boss_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	slash_sprite.texture = _build_slash_tex()
	slash_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	slash_sprite.visible = false
	dmg_label.visible = false
	_boss_home = boss_sprite.position
	_hero_home = hero_sprite.position
	_update_hud()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		if _boss_hp <= 0.0:
			_reset_arena()
		else:
			_trigger_attack()
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_J:
				_juice_enabled = not _juice_enabled
				_update_hud()
			KEY_R:
				_rage_on = not _rage_on
				juice.set_rage_glow(1.0 if _rage_on else 0.0)
			KEY_D:
				juice.play_pixel_dissolve(0.75)
			KEY_F:
				_reset_arena()


func _trigger_attack() -> void:
	var gen := _reset_gen
	var is_finisher := _boss_hp <= 25.0 and _boss_hp > 0.0
	_boss_hp = maxf(0.0, _boss_hp - 25.0)

	if _attack_tw and _attack_tw.is_running():
		_attack_tw.kill()
	if _kb_tw and _kb_tw.is_running():
		_kb_tw.kill()
		boss_sprite.position = _boss_home

	hero_sprite.position = _hero_home + Vector2(68, 0)
	_attack_tw = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_attack_tw.tween_property(hero_sprite, "position", _hero_home, 0.22).set_delay((0.13 if is_finisher else 0.09) if _juice_enabled else 0.04)

	# Crisp procedural sword arc
	if _slash_tw and _slash_tw.is_running():
		_slash_tw.kill()
	slash_sprite.visible = true
	slash_sprite.modulate = Color(1.0, 0.96, 0.65, 1.0) if _juice_enabled else Color(0.8, 0.85, 0.95, 0.85)
	_slash_tw = create_tween()
	_slash_tw.tween_property(slash_sprite, "modulate:a", 0.0, 0.16)
	_slash_tw.tween_callback(func() -> void: slash_sprite.visible = false)

	# Floating damage popup cleanly below Boss HP bar
	_spawn_dmg_text("-2450 CRIT!" if is_finisher else "-980", Color("#fde047") if is_finisher else Color.WHITE)

	if _juice_enabled:
		var freeze_dur := 130.0 if is_finisher else 90.0
		juice.hit_flash(freeze_dur / 1000.0, Color.WHITE)
		juice.play_squash_stretch(1.28, 0.76, 0.16)
		cam.hit_punch(0.04 if is_finisher else 0.03, freeze_dur / 1000.0, 7.0 if is_finisher else 4.5)
		var targets: Array[Node] = [hero_sprite, boss_sprite]
		hitstop.freeze_nodes_ms(targets, freeze_dur, boss_sprite, 4.0 if is_finisher else 3.0)
		if _boss_hp <= 0.0:
			await get_tree().create_timer(0.15, true, false, true).timeout
			if gen == _reset_gen and _boss_hp <= 0.0:
				juice.play_pixel_dissolve(0.75)
	else:
		# Raw 0ms hit (no hitstop, no flash, no camera punch)
		boss_sprite.position = _boss_home + Vector2(6, 0)
		_kb_tw = create_tween()
		_kb_tw.tween_property(boss_sprite, "position", _boss_home, 0.12)

	_update_hud()


func _spawn_dmg_text(txt: String, col: Color) -> void:
	if _dmg_tw and _dmg_tw.is_running():
		_dmg_tw.kill()
	dmg_label.text = txt
	dmg_label.modulate = col
	dmg_label.position = Vector2(374, 108)
	dmg_label.visible = true
	_dmg_tw = create_tween().set_parallel(true)
	_dmg_tw.tween_property(dmg_label, "position:y", 88.0, 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_dmg_tw.tween_property(dmg_label, "modulate:a", 0.0, 0.42).set_delay(0.12)


func _reset_arena() -> void:
	_reset_gen += 1
	_boss_hp = 100.0
	_rage_on = false
	for tw in [_attack_tw, _slash_tw, _dmg_tw, _kb_tw, _lag_tw]:
		if tw and tw.is_running():
			tw.kill()
	slash_sprite.visible = false
	dmg_label.visible = false
	boss_sprite.position = _boss_home
	hero_sprite.position = _hero_home
	juice.reset_effects()
	_update_hud()


func _update_hud() -> void:
	var ratio := clampf(_boss_hp / 100.0, 0.0, 1.0)
	hp_bar_fill.size.x = 220.0 * ratio
	if _lag_tw and _lag_tw.is_running():
		_lag_tw.kill()
	_lag_tw = create_tween()
	_lag_tw.tween_property(hp_lag_fill, "size:x", 220.0 * ratio, 0.30 if _juice_enabled else 0.02)
	if _juice_enabled:
		mode_label.text = "MODE: JUICE ON  (90ms Hitstop + 2-Frame Flash + Shake + Zoom Punch)"
		mode_label.modulate = Color("#4ade80")
	else:
		mode_label.text = "MODE: JUICE OFF (0ms Raw Hit - Press [J] to compare!)"
		mode_label.modulate = Color("#f87171")


func _build_knight_tex() -> ImageTexture:
	var img := Image.create(24, 24, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in range(4, 21):
		for x in range(6, 16):
			var c := Color("#94a3b8") if y < 11 else Color("#f59e0b")
			if y >= 17:
				c = Color("#78350f")
			img.set_pixel(x, y, c)
	for x in range(15, 23):
		img.set_pixel(x, 12, Color("#fef08a"))
		img.set_pixel(x, 13, Color("#fb923c"))
	img.set_pixel(11, 7, Color("#38bdf8"))
	img.set_pixel(13, 7, Color("#38bdf8"))
	return ImageTexture.create_from_image(img)


func _build_boss_tex() -> ImageTexture:
	var img := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in range(6, 28):
		for x in range(7, 25):
			var c := Color("#581c87") if y > 14 else Color("#7e22ce")
			if x <= 9 or x >= 22:
				c = Color("#9f1239")
			img.set_pixel(x, y, c)
	for i in range(4):
		img.set_pixel(8 - i, 5 - i, Color("#fde047"))
		img.set_pixel(23 + i, 5 - i, Color("#fde047"))
	for x in [12, 13, 18, 19]:
		img.set_pixel(x, 11, Color("#f97316"))
	for y in range(16, 19):
		for x in range(14, 18):
			img.set_pixel(x, y, Color("#ef4444"))
	return ImageTexture.create_from_image(img)


func _build_slash_tex() -> ImageTexture:
	var img := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in range(32):
		for x in range(32):
			var dx := float(x - 10)
			var dy := float(y - 16)
			var d := sqrt(dx * dx + dy * dy)
			if d >= 10.0 and d <= 15.0 and dx > -2.0:
				img.set_pixel(x, y, Color("#fef08a") if d >= 12.5 else Color("#fb923c"))
	return ImageTexture.create_from_image(img)
