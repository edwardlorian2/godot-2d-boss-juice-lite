@icon("res://addons/boss_juice_lite/icon.svg")
class_name HitstopManager
extends Node
## Frame-accurate 2D Hitstop helper supporting both Engine.time_scale and selective per-node pausing.

var _active_global: bool = false
var _node_locks: Dictionary = {} # instance_id -> {node, prev_mode, orig_pos, jitter_px, until_ms}


## Global hitstop using Engine.time_scale (timer ignores time_scale so it always recovers cleanly).
func freeze_ms(duration_ms: float = 90.0, time_scale: float = 0.04) -> void:
	if _active_global or duration_ms <= 0.0:
		return
	_active_global = true
	var prev_scale := Engine.time_scale
	Engine.time_scale = clampf(time_scale, 0.0, 1.0)
	await get_tree().create_timer(duration_ms / 1000.0, true, false, true).timeout
	Engine.time_scale = prev_scale
	_active_global = false


## Selective per-node hitstop: pauses ONLY the passed nodes while torches/particles keep running!
## Re-entrancy safe: overlapping hits extend the freeze without overwriting original process_mode or position.
func freeze_nodes_ms(nodes: Array, duration_ms: float = 90.0, jitter_target: Node2D = null, jitter_px: float = 3.0) -> void:
	if duration_ms <= 0.0:
		return
	var target_until := Time.get_ticks_msec() + int(roundf(duration_ms))
	var jitter_id := jitter_target.get_instance_id() if is_instance_valid(jitter_target) else -1

	for item in nodes:
		if not (item is Node) or not is_instance_valid(item):
			continue
		var n: Node = item as Node
		var nid := n.get_instance_id()
		if _node_locks.has(nid):
			_node_locks[nid]["until_ms"] = maxi(_node_locks[nid]["until_ms"], target_until)
			if nid == jitter_id and jitter_px > 0.0:
				_node_locks[nid]["jitter_px"] = maxf(_node_locks[nid]["jitter_px"], jitter_px)
		else:
			var is_j := (nid == jitter_id and jitter_px > 0.0 and n is Node2D)
			_node_locks[nid] = {
				"node": n,
				"prev_mode": n.process_mode,
				"has_jitter": is_j,
				"orig_pos": (n as Node2D).position if is_j else Vector2.ZERO,
				"jitter_px": jitter_px if is_j else 0.0,
				"until_ms": target_until,
			}
			n.process_mode = Node.PROCESS_MODE_DISABLED

	# If jitter_target wasn't included in nodes, still handle jitter cleanly without drifting orig_pos
	if jitter_id != -1 and not _node_locks.has(jitter_id) and jitter_px > 0.0:
		_node_locks[jitter_id] = {
			"node": jitter_target,
			"prev_mode": jitter_target.process_mode,
			"has_jitter": true,
			"orig_pos": jitter_target.position,
			"jitter_px": jitter_px,
			"until_ms": target_until,
			"restore_mode": false,
		}


func _process(_delta: float) -> void:
	if _node_locks.is_empty():
		return
	var now := Time.get_ticks_msec()
	var expired: Array = []
	for nid in _node_locks.keys():
		var entry: Dictionary = _node_locks[nid]
		var n: Node = entry["node"]
		if not is_instance_valid(n):
			expired.append(nid)
			continue
		if now >= entry["until_ms"]:
			if entry["has_jitter"] and n is Node2D:
				(n as Node2D).position = entry["orig_pos"]
			if entry.get("restore_mode", true):
				n.process_mode = entry["prev_mode"] as Node.ProcessMode
			expired.append(nid)
		elif entry["has_jitter"] and n is Node2D:
			var sign_x := 1.0 if int(now / 11) % 2 == 0 else -1.0
			(n as Node2D).position = entry["orig_pos"] + Vector2(roundf(sign_x * entry["jitter_px"]), 0.0)

	for nid in expired:
		_node_locks.erase(nid)
