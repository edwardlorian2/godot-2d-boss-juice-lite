# 2D Boss Juice Lite (Godot 4.x)

Lightweight, zero-dependency Godot 4 plugin for crisp 2D combat feel: frame-accurate hitstop, pixel-snapped camera punch & shake, Atlas UV-safe sprite sheet outline & hit flash (zero neighbor bleeding on `Sprite2D` `hframes`/`vframes` grids), and zero-texture Bayer 4x4 pixel dissolve (tested on Godot Engine 4.3.stable).

Licensed under **MIT** (free for personal, game jam, and commercial projects).

> **Workflow note:** Helper code and docs were AI-assisted, then tested and verified live in Godot Engine 4.3.stable (`gl_compatibility` & Forward+). All 3 shaders use pure deterministic math with zero external textures.

## What's Included
- **`HitstopManager`** (`hitstop_manager.gd`):
  - `freeze_ms(90.0)`: Global `Engine.time_scale` hitstop with an `ignore_time_scale` timer so it never hangs.
  - `freeze_nodes_ms([player, boss], 90.0, boss, 3.0)`: Selective per-node hitstop + target micro-jitter so background particles and torches stay alive.
- **`CameraPunch2D`** (`camera_punch_2d.gd`):
  - Pixel-snapped trauma shake + subtle `3%` hitstop zoom punch (`hit_punch(0.03, 0.09, 5.0)`).
- **`BossJuiceSprite`** (`boss_juice_sprite.gd`):
  - Drop under any `Sprite2D` or `AnimatedSprite2D` for 1-line `hit_flash()`, `play_squash_stretch()`, `set_rage_glow()`, and `play_pixel_dissolve()`.
- **`AtlasUVSafeSprite`** (`atlas_uv_safe_sprite.gd`):
  - Extends `Sprite2D` to auto-sync `hframes`/`vframes` into `atlas_uv_safe_outline_hitflash.gdshader` (`sync_atlas_grid()`) and provides a combo-safe `trigger_hit_flash(duration_sec, color)` immune to `Engine.time_scale` hitstop.
- **3 Zero-Texture Pure-Math `.gdshader` Files:**
  - `atlas_uv_safe_outline_hitflash.gdshader` (**NEW in v1.1!** Cell-clamped 4/8-way crisp pixel outline + hit flash with zero neighbor-frame bleeding on tight sprite sheets; `custom_samplers`-warning-free on Godot 4.3 WebGL/GL Compatibility)
  - `boss_hit_flash_outline.gdshader` (4/8-way crisp pixel outline + white hit flash + Phase-2 rage pulse)
  - `boss_pixel_dissolve.gdshader` (zero-blur Bayer 4x4 ordered-dither dissolve with customizable fire/frost/void burn edges)

## Quick Install
1. Install directly from the **Godot AssetLib** tab (or copy `addons/boss_juice_lite/` into your project's `res://addons/`).
2. Enable **2D Boss Juice Lite** in `Project -> Project Settings -> Plugins`.
3. Add `HitstopManager`, `CameraPunch2D`, and `BossJuiceSprite` (as a child of your enemy `Sprite2D`).

## 4-Line Combat Hit Example (60 FPS)
```gdscript
$BossSprite/BossJuiceSprite.hit_flash(0.09, Color.WHITE)
$BossSprite/BossJuiceSprite.play_squash_stretch(1.25, 0.78)
$CameraPunch2D.hit_punch(0.03, 0.09, 5.0)
$HitstopManager.freeze_ms(90.0) # 130.0 for boss finishers!
```

## Optional Free Browser Tools & Extra Assets
This Godot 4 plugin is completely free and MIT-licensed. If you want to design custom pixel VFX sheets, shaders, or destruction strips right in your browser (zero login required) or grab ready-to-drop combat FX + 16-bit WAV SFX:
- **Try all 3 live browser tools (zero login):** https://edwardlorian2.github.io/ ([PixelBurst 2D](https://edwardlorian.itch.io/pixelburst-2d) | [ShaderKnit 2D](https://edwardlorian.itch.io/shaderknit-2d) | [ShatterKnit 2D](https://edwardlorian.itch.io/shatterknit-2d))
- **Free CC0 Atlas UV-Safe Outline + Hit-Flash Standalone ZIP (Godot 4.3+, Gumroad `$0+`):** https://lorialck.gumroad.com/l/atlas-uv-safe-outline-godot4
- **Free 95-file CC0 Boss FX + 20 WAV SFX + 5 Shaders Starter Pack (itch.io):** https://edwardlorian.itch.io/free-2d-boss-fx-wav-godot-pack
- **Free CC0 90ms Hitstop + Hit-Flash Mini Kit (Godot 4 & Unity 2D, Gumroad `$0+`):** https://lorialck.gumroad.com/l/2d-hitstop-minikit
- **Full 350+ Multi-Biome FX Suite + 30 Shaders + 96 WAVs + 3 Offline HTML5 Studios:** [itch.io (Winter Sale -25%)](https://edwardlorian.itch.io/indie-2d-studio-mega-pack) | [Gumroad (`STARTER25` -25%)](https://lorialck.gumroad.com/l/indie-2d-fx-bundle/STARTER25)
