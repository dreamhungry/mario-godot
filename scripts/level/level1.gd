extends Node2D

const FlagParts := preload("res://scripts/entities/flagpole.gd")
const BrickScript := preload("res://scripts/entities/brick.gd")

var game_info: Dictionary
var current_time := 0
var state := C.NOT_FROZEN
var next := C.LOAD_SCREEN
var done := false
var death_timer := 0
var flag_timer := 0
var flag_score: FloatingScore
var flag_score_total := 0
var viewport_x := 0.0
var overhead: OverheadInfo
var score_layer: CanvasLayer
var camera: Camera2D
var mario: Mario
var flag: Object

var colliders: Array = []
var bricks: Array = []
var coin_boxes: Array = []
var coins: Array = []
var powerups: Array = []
var enemies: Array = []
var shells: Array = []
var dying: Array = []
var brick_pieces: Array = []
var flag_parts: Array = []
var checkpoints: Array = []
var enemy_group_list: Array = []
var scores: Array = []


func _init() -> void:
	var background := Sprite2D.new()
	background.centered = false
	background.texture = Gfx.texture("level_1")
	background.scale = Vector2(C.BACKGROUND_MULTIPLIER, C.BACKGROUND_MULTIPLIER)
	background.z_index = C.LAYER_BACKGROUND
	add_child(background)
	camera = Camera2D.new()
	camera.position = Vector2(C.SCREEN_WIDTH / 2.0, C.SCREEN_HEIGHT / 2.0)
	add_child(camera)
	score_layer = CanvasLayer.new()
	score_layer.layer = 5
	add_child(score_layer)


func startup(info: Dictionary) -> void:
	game_info = info
	game_info[C.CURRENT_TIME] = Time.get_ticks_msec()
	game_info[C.LEVEL_STATE] = C.NOT_FROZEN
	game_info[C.MARIO_DEAD] = false
	state = C.NOT_FROZEN
	death_timer = 0
	flag_timer = 0
	flag_score = null
	flag_score_total = 0
	viewport_x = game_info[C.CAMERA_START_X]
	overhead = OverheadInfo.new(game_info, C.LEVEL)
	add_child(overhead)
	SoundManager.setup_for(C.LEVEL, overhead, game_info)
	setup_colliders()
	setup_bricks()
	setup_coin_boxes()
	setup_flag_pole()
	setup_enemies()
	setup_mario()
	setup_checkpoints()


func setup_colliders() -> void:
	for r in LevelData.ground(): colliders.append(r)
	for r in LevelData.pipes(): colliders.append(r)
	for r in LevelData.steps(): colliders.append(r)


func setup_bricks() -> void:
	for d in LevelData.bricks():
		bricks.append(Brick.new(self, d.x, d.y, d.contents))


func setup_coin_boxes() -> void:
	for d in LevelData.coin_boxes():
		coin_boxes.append(CoinBox.new(self, d.x, d.y, d.contents))


func setup_flag_pole() -> void:
	flag = FlagParts.PoleFlag.new(self, 8505, 100)
	flag_parts.append(flag)
	for y in LevelData.pole_y_positions():
		flag_parts.append(FlagParts.Pole.new(self, 8505, y))
	flag_parts.append(FlagParts.Finial.new(self, 8507, 97))


func setup_enemies() -> void:
	for group_spec in LevelData.enemy_groups():
		var group: Array = []
		for spec in group_spec:
			var e := Enemy.new(self, spec.type, 0, spec.y)
			e.alive = false
			e.visible = false
			e.sync()
			group.append(e)
		enemy_group_list.append(group)


func setup_mario() -> void:
	mario = Mario.new(self)
	var start_x := viewport_x + 110
	var args := OS.get_cmdline_user_args()
	if args.has("--start-x"):
		var i := args.find("--start-x")
		if i + 1 < args.size():
			start_x = float(args[i + 1])
	mario.rect.position.x = start_x
	mario.rect.position.y = C.GROUND_HEIGHT - mario.rect.size.y


func setup_checkpoints() -> void:
	for d in LevelData.checkpoints():
		checkpoints.append({
			"name": d.name,
			"rect": Rect2(d.x, d.y, d.w, d.h),
			"used": false,
		})


var _stats_dumped := false


func _physics_process(_delta: float) -> void:
	current_time = Time.get_ticks_msec()
	game_info[C.CURRENT_TIME] = current_time
	if OS.get_cmdline_user_args().has("--auto-play"):
		Input.action_press("right")
		Input.action_press("action")
	if OS.get_cmdline_user_args().has("--auto-jump"):
		if Engine.get_physics_frames() % 45 < 20:
			Input.action_press("jump")
		else:
			Input.action_release("jump")
	if not _stats_dumped and (OS.get_cmdline_args().has("--dump-stats") or OS.get_cmdline_user_args().has("--dump-stats")):
		_stats_dumped = true
		print("level=%d ground=%d camera_max=%d mario_x=%.0f mario_bottom=%.0f colliders=%d bricks=%d boxes=%d enemies=%d" % [
			LevelData.LEVEL_WIDTH, C.GROUND_HEIGHT, LevelData.LEVEL_WIDTH - C.SCREEN_WIDTH,
			mario.rect.position.x, mario.rect.end.y, colliders.size(), bricks.size(),
			coin_boxes.size(), enemy_group_list.size(),
		])
		print("snapi: 0.5=%d -0.5=%d 1.5=%d -1.5=%d" % [
			Physics.snapi(0.5), Physics.snapi(-0.5), Physics.snapi(1.5), Physics.snapi(-1.5),
		])
	if OS.get_cmdline_user_args().has("--trace") and Engine.get_physics_frames() % 60 == 0:
		print("t=%d x=%.0f y=%.0f state=%s score=%d coins=%d enemies=%d powerups=%d shells=%d dying=%d time=%d" % [
			current_time, mario.rect.position.x, mario.rect.position.y, mario.state,
			game_info[C.SCORE], game_info[C.COIN_TOTAL], enemies.size(), powerups.size(),
			shells.size(), dying.size(), overhead.time,
		])
	handle_states()
	check_if_time_out()
	sync_all()
	SoundManager.update_state(game_info, mario)
	if done:
		get_parent().change_state(next)


func handle_states() -> void:
	match state:
		C.FROZEN: update_during_transition_state()
		C.NOT_FROZEN: update_all_sprites()
		C.IN_CASTLE: update_while_in_castle()
		C.FLAG_AND_FIREWORKS: update_flag_and_fireworks()


func sync_all() -> void:
	for arr in _arrays():
		for e in arr:
			e.sync()
	mario.sync()
	camera.position.x = viewport_x + C.SCREEN_WIDTH / 2.0


func _arrays() -> Array:
	return [bricks, coin_boxes, coins, powerups, enemies, shells, dying,
		brick_pieces, flag_parts]


func _first(r: Rect2, arr: Array) -> Object:
	for e in arr:
		if e.alive and Physics.overlaps(r, e.rect):
			return e
	return null


func _collider_index(r: Rect2) -> int:
	return Physics.first_overlap_index(r, colliders)


func _entity_rects(arr: Array) -> Array:
	var result: Array = []
	for e in arr:
		if e.alive:
			result.append(e.rect)
	return result


func _kill_and_move(e: Object, arr: Array) -> void:
	_remove_from_all(e)
	e.alive = true
	if not arr.has(e):
		arr.append(e)


func _remove_from_all(e: Object) -> void:
	for arr in _arrays():
		arr.erase(e)


func _prune() -> void:
	for arr in _arrays():
		for e in arr.duplicate():
			if not e.alive:
				arr.erase(e)
				e.destroy()


func spawn_coin(x: float, y: float) -> void:
	coins.append(Coin.new(self, x, y))


func spawn_powerup(kind: String, x: float, y: float) -> void:
	powerups.append(Powerup.new(self, kind, x, y))


func spawn_fireball(x: float, y: float, facing_right: bool) -> void:
	powerups.append(Powerup.new(self, C.FIREBALL, x, y, facing_right))


func spawn_score(x: float, y: float, value: int) -> void:
	scores.append(FloatingScore.new(score_layer, C.LAYER_SCORE, x, y, value))


# ---------------------------------------------------------------- update paths

func update_during_transition_state() -> void:
	mario.update(game_info, powerups)
	update_scores()
	for cb in coin_boxes:
		cb.update(game_info)
	update_flag_parts()
	check_if_mario_in_transition_state()
	check_flag()
	check_for_mario_death()
	overhead.update(game_info, mario)
	_prune()


func update_all_sprites() -> void:
	mario.update(game_info, powerups)
	update_scores()
	update_flag_parts()
	check_points_check()
	for e in enemies:
		e.update(game_info)
	for e in dying:
		e.update(game_info)
	for s in shells:
		s.update(game_info)
	for b in bricks:
		b.update()
	for cb in coin_boxes:
		cb.update(game_info)
	for p in powerups:
		p.update(game_info, viewport_x)
	for c in coins:
		c.update(game_info, viewport_x)
	for bp in brick_pieces:
		bp.update()
	adjust_sprite_positions()
	check_if_mario_in_transition_state()
	check_for_mario_death()
	update_viewport()
	overhead.update(game_info, mario)
	_prune()


func update_scores() -> void:
	for s in scores.duplicate():
		s.update()
		var limit := 130 if int(s.score_string) == 1000 else 75
		if s.y - s.digit_y() > limit:
			s.kill()
			scores.erase(s)
	if flag_score != null:
		flag_score.update()
		check_to_add_flag_score()


func update_flag_parts() -> void:
	for fp in flag_parts:
		if fp.has_method("update"):
			fp.update()


func check_if_mario_in_transition_state() -> void:
	if mario.in_transition_state:
		game_info[C.LEVEL_STATE] = C.FROZEN
		state = C.FROZEN
	elif state == C.FROZEN:
		game_info[C.LEVEL_STATE] = C.NOT_FROZEN
		state = C.NOT_FROZEN


# ---------------------------------------------------------------- checkpoints

func check_points_check() -> void:
	var cp: Dictionary = {}
	for c in checkpoints:
		if not c.used and Physics.overlaps(mario.rect, c.rect):
			cp = c
			break
	if cp.is_empty():
		return
	cp.used = true
	var cp_name: String = cp.name
	var index := int(cp_name)
	if index >= 1 and index <= 10:
		var group: Array = enemy_group_list[index - 1]
		for i in range(group.size()):
			var e = group[i]
			e.rect.position.x = viewport_x + C.SCREEN_WIDTH + i * 60
			e.alive = true
			e.visible = true
			if not enemies.has(e):
				enemies.append(e)
	elif cp_name == "11":
		mario.state = C.FLAGPOLE
		mario.invincible = false
		mario.flag_pole_right = cp.rect.end.x
		if mario.rect.end.y < flag.rect.position.y:
			mario.rect.position.y = flag.rect.position.y - mario.rect.size.y
		flag.state = C.SLIDE_DOWN
		create_flag_points()
	elif cp_name == "12":
		state = C.IN_CASTLE
		mario.visible = false
		mario.in_castle = true
		overhead.state = C.FAST_COUNT_DOWN
	elif cp_name == "secret_mushroom" and mario.y_vel < 0:
		var box := CoinBox.new(self, cp.rect.position.x, cp.rect.end.y - 40, C.LIFE_MUSHROOM)
		coin_boxes.append(box)
		box.start_bump()
		mario.y_vel = 7
		mario.rect.position.y = box.rect.end.y
		mario.state = C.FALL


func create_flag_points() -> void:
	var bottom := mario.rect.end.y
	var points := 5000
	if bottom > C.GROUND_HEIGHT - 80:
		points = 100
	elif bottom > C.GROUND_HEIGHT - 200:
		points = 400
	elif bottom > C.GROUND_HEIGHT - 280:
		points = 800
	elif bottom > C.GROUND_HEIGHT - 400:
		points = 2000
	flag_score_total = points
	flag_score = FloatingScore.new(self, C.LAYER_SCORE, 8518, C.GROUND_HEIGHT - 60, points, true)


func check_to_add_flag_score() -> void:
	if flag_score != null and flag_score.y_vel == 0:
		game_info[C.SCORE] += flag_score_total
		flag_score_total = 0


# ---------------------------------------------------------------- positions

func adjust_sprite_positions() -> void:
	adjust_mario_position()
	adjust_enemy_position()
	adjust_shell_position()
	adjust_powerup_position()


func adjust_mario_position() -> void:
	mario.rect.position.x += Physics.snapi(mario.x_vel)
	check_mario_x_collisions()
	if not mario.in_transition_state:
		mario.rect.position.y += Physics.snapi(mario.y_vel)
		check_mario_y_collisions()
	if mario.rect.position.x < viewport_x + 5:
		mario.rect.position.x = viewport_x + 5


func check_mario_x_collisions() -> void:
	var cb := _first(mario.rect, coin_boxes)
	var brick := _first(mario.rect, bricks)
	var ci := _collider_index(mario.rect)
	var enemy := _first(mario.rect, enemies)
	var shell := _first(mario.rect, shells)
	var powerup := _first(mario.rect, powerups)
	if cb != null:
		adjust_mario_for_x_collisions(cb.rect)
	elif brick != null:
		adjust_mario_for_x_collisions(brick.rect)
	elif ci >= 0:
		adjust_mario_for_x_collisions(colliders[ci])
	elif enemy != null:
		if mario.invincible:
			SoundManager.sfx("kick")
			game_info[C.SCORE] += 100
			spawn_score(mario.rect.end.x - viewport_x, mario.rect.position.y, 100)
			enemy.kill()
			enemy.start_death_jump(C.RIGHT)
			_kill_and_move(enemy, dying)
		elif mario.big:
			SoundManager.sfx("pipe")
			mario.fire = false
			mario.y_vel = -1
			mario.state = C.BIG_TO_SMALL
			convert_fireflowers_to_mushrooms()
		elif mario.hurt_invincible:
			pass
		else:
			mario.start_death_jump(game_info)
			state = C.FROZEN
	elif shell != null:
		adjust_mario_for_x_shell_collisions(shell)
	elif powerup != null:
		match powerup.name:
			C.STAR:
				game_info[C.SCORE] += 1000
				spawn_score(mario.rect.get_center().x - viewport_x, mario.rect.position.y, 1000)
				mario.invincible = true
				mario.invincible_start_timer = current_time
			C.MUSHROOM:
				SoundManager.sfx("powerup")
				game_info[C.SCORE] += 1000
				spawn_score(mario.rect.get_center().x - viewport_x, mario.rect.position.y - 20, 1000)
				mario.y_vel = -1
				mario.state = C.SMALL_TO_BIG
				mario.in_transition_state = true
				convert_mushrooms_to_fireflowers()
			C.LIFE_MUSHROOM:
				spawn_score(powerup.rect.end.x - viewport_x, powerup.rect.position.y, int(C.ONEUP))
				game_info[C.LIVES] += 1
				SoundManager.sfx("one_up")
			C.FIREFLOWER:
				SoundManager.sfx("powerup")
				game_info[C.SCORE] += 1000
				spawn_score(mario.rect.get_center().x - viewport_x, mario.rect.position.y, 1000)
				if mario.big and not mario.fire:
					mario.state = C.BIG_TO_FIRE
					mario.in_transition_state = true
				elif not mario.big:
					mario.state = C.SMALL_TO_BIG
					mario.in_transition_state = true
					convert_mushrooms_to_fireflowers()
		if powerup.name != C.FIREBALL:
			powerup.kill()


func convert_mushrooms_to_fireflowers() -> void:
	for b in bricks:
		if b.contents == C.MUSHROOM:
			b.contents = C.FIREFLOWER
	for cb in coin_boxes:
		if cb.contents == C.MUSHROOM:
			cb.contents = C.FIREFLOWER


func convert_fireflowers_to_mushrooms() -> void:
	for b in bricks:
		if b.contents == C.FIREFLOWER:
			b.contents = C.MUSHROOM
	for cb in coin_boxes:
		if cb.contents == C.FIREFLOWER:
			cb.contents = C.MUSHROOM


func adjust_mario_for_x_collisions(c: Rect2) -> void:
	if mario.rect.position.x < c.position.x:
		mario.rect.position.x = c.position.x - mario.rect.size.x
	else:
		mario.rect.position.x = c.end.x
	mario.x_vel = 0


func adjust_mario_for_x_shell_collisions(shell) -> void:
	if shell.state == C.JUMPED_ON:
		if mario.rect.position.x < shell.rect.position.x:
			game_info[C.SCORE] += 400
			spawn_score(shell.rect.get_center().x - viewport_x, shell.rect.position.y, 400)
			mario.rect.position.x = shell.rect.position.x - mario.rect.size.x
			shell.direction = C.RIGHT
			shell.x_vel = 5
			shell.rect.position.x += 5
		else:
			mario.rect.position.x = shell.rect.end.x
			shell.direction = C.LEFT
			shell.x_vel = -5
			shell.rect.position.x -= 5
		shell.state = C.SHELL_SLIDE
	elif shell.state == C.SHELL_SLIDE:
		if mario.big and not mario.invincible:
			mario.state = C.BIG_TO_SMALL
		elif mario.invincible:
			game_info[C.SCORE] += 200
			spawn_score(shell.rect.end.x - viewport_x, shell.rect.position.y, 200)
			shell.kill()
			_kill_and_move(shell, dying)
			shell.start_death_jump(C.RIGHT)
		elif not mario.hurt_invincible:
			state = C.FROZEN
			mario.start_death_jump(game_info)


func check_mario_y_collisions() -> void:
	var ci := _collider_index(mario.rect)
	var enemy := _first(mario.rect, enemies)
	var shell := _first(mario.rect, shells)
	var brick := _first(mario.rect, bricks)
	var cb := _first(mario.rect, coin_boxes)
	var powerup := _first(mario.rect, powerups)
	var pair := prevent_collision_conflict(brick, cb)
	brick = pair[0]
	cb = pair[1]
	if cb != null:
		adjust_mario_for_y_coin_box_collisions(cb)
	elif brick != null:
		adjust_mario_for_y_brick_collisions(brick)
	elif ci >= 0:
		adjust_mario_for_y_ground_collisions(colliders[ci])
	elif enemy != null:
		if mario.invincible:
			SoundManager.sfx("kick")
			enemy.kill()
			_kill_and_move(enemy, dying)
			enemy.start_death_jump(C.RIGHT)
		else:
			adjust_mario_for_y_enemy_collisions(enemy)
	elif shell != null:
		adjust_mario_for_y_shell_collisions(shell)
	elif powerup != null and powerup.name == C.STAR:
		SoundManager.sfx("powerup")
		powerup.kill()
		mario.invincible = true
		mario.invincible_start_timer = current_time
	test_if_mario_is_falling()


func prevent_collision_conflict(obstacle1: Object, obstacle2: Object) -> Array:
	if obstacle1 != null and obstacle2 != null:
		var d1 := absf(mario.rect.get_center().x - obstacle1.rect.get_center().x)
		var d2 := absf(mario.rect.get_center().x - obstacle2.rect.get_center().x)
		if d1 < d2:
			obstacle2 = null
		else:
			obstacle1 = null
	return [obstacle1, obstacle2]


func adjust_mario_for_y_coin_box_collisions(cb) -> void:
	if mario.rect.position.y > cb.rect.position.y:
		if cb.state == C.RESTING:
			if cb.contents == C.COIN:
				game_info[C.SCORE] += 200
				cb.start_bump()
				game_info[C.COIN_TOTAL] += 1
			else:
				cb.start_bump()
		SoundManager.sfx("bump")
		mario.y_vel = 7
		mario.rect.position.y = cb.rect.end.y
		mario.state = C.FALL
	else:
		mario.y_vel = 0
		mario.rect.position.y = cb.rect.position.y - mario.rect.size.y
		mario.state = C.WALK


func adjust_mario_for_y_brick_collisions(brick) -> void:
	if mario.rect.position.y > brick.rect.position.y:
		if brick.state == C.RESTING:
			if mario.big and brick.contents == "":
				SoundManager.sfx("brick_smash")
				check_if_enemy_on_brick(brick)
				brick.kill()
				var half: float = brick.rect.size.y / 2.0
				for spec in [[brick.rect.position.x, brick.rect.position.y - half, -2, -12],
						[brick.rect.end.x, brick.rect.position.y - half, 2, -12],
						[brick.rect.position.x, brick.rect.position.y, -2, -6],
						[brick.rect.end.x, brick.rect.position.y, 2, -6]]:
					brick_pieces.append(BrickScript.BrickPiece.new(self, spec[0], spec[1], spec[2], spec[3]))
			else:
				SoundManager.sfx("bump")
				if brick.coin_total > 0:
					game_info[C.COIN_TOTAL] += 1
					game_info[C.SCORE] += 200
				check_if_enemy_on_brick(brick)
				brick.start_bump()
		elif brick.state == C.OPENED:
			SoundManager.sfx("bump")
		mario.y_vel = 7
		mario.rect.position.y = brick.rect.end.y
		mario.state = C.FALL
	else:
		mario.y_vel = 0
		mario.rect.position.y = brick.rect.position.y - mario.rect.size.y
		mario.state = C.WALK


func check_if_enemy_on_brick(brick) -> void:
	brick.rect.position.y -= 5
	var enemy := _first(brick.rect, enemies)
	if enemy != null:
		SoundManager.sfx("kick")
		game_info[C.SCORE] += 100
		spawn_score(enemy.rect.get_center().x - viewport_x, enemy.rect.position.y, 100)
		enemy.kill()
		_kill_and_move(enemy, dying)
		enemy.start_death_jump(C.RIGHT if mario.rect.get_center().x > brick.rect.get_center().x else C.LEFT)
	brick.rect.position.y += 5


func adjust_mario_for_y_ground_collisions(c: Rect2) -> void:
	if c.end.y > mario.rect.end.y:
		mario.y_vel = 0
		mario.rect.position.y = c.position.y - mario.rect.size.y
		mario.state = C.WALKING_TO_CASTLE if mario.state == C.END_OF_LEVEL_FALL else C.WALK
	elif c.position.y < mario.rect.position.y:
		mario.y_vel = 7
		mario.rect.position.y = c.end.y
		mario.state = C.FALL


func test_if_mario_is_falling() -> void:
	mario.rect.position.y += 1
	var rects: Array = [] + colliders + _entity_rects(bricks) + _entity_rects(coin_boxes)
	if not Physics.any_overlap(mario.rect, rects):
		var skip := [C.JUMP, C.DEATH_JUMP, C.SMALL_TO_BIG, C.BIG_TO_FIRE,
			C.BIG_TO_SMALL, C.FLAGPOLE, C.WALKING_TO_CASTLE, C.END_OF_LEVEL_FALL]
		if not skip.has(mario.state):
			mario.state = C.FALL
		elif mario.state == C.WALKING_TO_CASTLE or mario.state == C.END_OF_LEVEL_FALL:
			mario.state = C.END_OF_LEVEL_FALL
	mario.rect.position.y -= 1


func adjust_mario_for_y_enemy_collisions(enemy) -> void:
	if mario.y_vel > 0:
		SoundManager.sfx("stomp")
		game_info[C.SCORE] += 100
		spawn_score(enemy.rect.get_center().x - viewport_x, enemy.rect.position.y, 100)
		enemy.state = C.JUMPED_ON
		enemy.kill()
		if enemy.name == C.GOOMBA:
			enemy.death_timer = current_time
			_kill_and_move(enemy, dying)
		else:
			_kill_and_move(enemy, shells)
		mario.rect.position.y = enemy.rect.position.y - mario.rect.size.y
		mario.state = C.JUMP
		mario.y_vel = -7


func adjust_mario_for_y_shell_collisions(shell) -> void:
	if mario.y_vel > 0:
		game_info[C.SCORE] += 400
		spawn_score(mario.rect.get_center().x - viewport_x, mario.rect.position.y, 400)
		if shell.state == C.JUMPED_ON:
			SoundManager.sfx("kick")
			shell.state = C.SHELL_SLIDE
			if mario.rect.get_center().x < shell.rect.get_center().x:
				shell.direction = C.RIGHT
				shell.rect.position.x = mario.rect.end.x + 5
			else:
				shell.direction = C.LEFT
				shell.rect.position.x = mario.rect.position.x - 5 - shell.rect.size.x
		else:
			shell.state = C.JUMPED_ON


# ---------------------------------------------------------------- enemies

func adjust_enemy_position() -> void:
	for e in enemies.duplicate():
		e.rect.position.x += e.x_vel
		check_enemy_x_collisions(e)
		e.rect.position.y += e.y_vel
		check_enemy_y_collisions(e)
		delete_if_off_screen(e)


func check_enemy_x_collisions(enemy) -> void:
	enemy.alive = false
	var ci := _collider_index(enemy.rect)
	var other := _first(enemy.rect, enemies)
	if ci >= 0:
		var c: Rect2 = colliders[ci]
		if enemy.direction == C.RIGHT:
			enemy.rect.position.x = c.position.x - enemy.rect.size.x
			enemy.direction = C.LEFT
			enemy.x_vel = -2
		else:
			enemy.rect.position.x = c.end.x
			enemy.direction = C.RIGHT
			enemy.x_vel = 2
	elif other != null:
		if enemy.direction == C.RIGHT:
			enemy.rect.position.x = other.rect.position.x - enemy.rect.size.x
			enemy.direction = C.LEFT
			other.direction = C.RIGHT
			enemy.x_vel = -2
			other.x_vel = 2
		else:
			enemy.rect.position.x = other.rect.end.x
			enemy.direction = C.RIGHT
			other.direction = C.LEFT
			enemy.x_vel = 2
			other.x_vel = -2
	enemy.alive = true


func check_enemy_y_collisions(enemy) -> void:
	var ci := _collider_index(enemy.rect)
	var brick := _first(enemy.rect, bricks)
	var cb := _first(enemy.rect, coin_boxes)
	if ci >= 0:
		var c: Rect2 = colliders[ci]
		if enemy.rect.end.y > c.end.y:
			enemy.y_vel = 7
			enemy.rect.position.y = c.end.y
			enemy.state = C.FALL
		else:
			enemy.y_vel = 0
			enemy.rect.position.y = c.position.y - enemy.rect.size.y
			enemy.state = C.WALK
	elif brick != null:
		if brick.state == C.BUMPED:
			enemy.kill()
			_kill_and_move(enemy, dying)
			enemy.start_death_jump(C.RIGHT if mario.rect.get_center().x > brick.rect.get_center().x else C.LEFT)
		elif enemy.rect.position.x > brick.rect.position.x:
			enemy.y_vel = 7
			enemy.rect.position.y = brick.rect.end.y
			enemy.state = C.FALL
		else:
			enemy.y_vel = 0
			enemy.rect.position.y = brick.rect.position.y - enemy.rect.size.y
			enemy.state = C.WALK
	elif cb != null:
		if cb.state == C.BUMPED:
			game_info[C.SCORE] += 100
			spawn_score(enemy.rect.get_center().x - viewport_x, enemy.rect.position.y, 100)
			enemy.kill()
			_kill_and_move(enemy, dying)
			enemy.start_death_jump(C.RIGHT if mario.rect.get_center().x > cb.rect.get_center().x else C.LEFT)
		elif enemy.rect.position.x > cb.rect.position.x:
			enemy.y_vel = 7
			enemy.rect.position.y = cb.rect.end.y
			enemy.state = C.FALL
		else:
			enemy.y_vel = 0
			enemy.rect.position.y = cb.rect.position.y - enemy.rect.size.y
			enemy.state = C.WALK
	else:
		enemy.rect.position.y += 1
		var rects: Array = [] + colliders + _entity_rects(coin_boxes) + _entity_rects(bricks)
		if not Physics.any_overlap(enemy.rect, rects) and enemy.state != C.JUMP:
			enemy.state = C.FALL
		enemy.rect.position.y -= 1


func adjust_shell_position() -> void:
	for s in shells.duplicate():
		s.rect.position.x += s.x_vel
		check_shell_x_collisions(s)
		s.rect.position.y += s.y_vel
		check_shell_y_collisions(s)
		delete_if_off_screen(s)


func check_shell_x_collisions(shell) -> void:
	var ci := _collider_index(shell.rect)
	var enemy := _first(shell.rect, enemies)
	if ci >= 0:
		SoundManager.sfx("bump")
		var c: Rect2 = colliders[ci]
		if shell.x_vel > 0:
			shell.direction = C.LEFT
			shell.rect.position.x = c.position.x - shell.rect.size.x
		else:
			shell.direction = C.RIGHT
			shell.rect.position.x = c.end.x
	if enemy != null:
		SoundManager.sfx("kick")
		game_info[C.SCORE] += 100
		spawn_score(enemy.rect.end.x - viewport_x, enemy.rect.position.y, 100)
		enemy.kill()
		_kill_and_move(enemy, dying)
		enemy.start_death_jump(shell.direction)


func check_shell_y_collisions(shell) -> void:
	var ci := _collider_index(shell.rect)
	if ci >= 0:
		shell.y_vel = 0
		shell.rect.position.y = colliders[ci].position.y - shell.rect.size.y
		shell.state = C.SHELL_SLIDE
	else:
		shell.rect.position.y += 1
		if _collider_index(shell.rect) < 0:
			shell.state = C.FALL
		shell.rect.position.y -= 1


func delete_if_off_screen(e) -> void:
	if e.rect.position.x < viewport_x - 300:
		e.kill()
	elif e.rect.position.y > C.SCREEN_HEIGHT:
		e.kill()
	elif e.state == C.SHELL_SLIDE and e.rect.position.x > viewport_x + C.SCREEN_WIDTH + 500:
		e.kill()


# ---------------------------------------------------------------- powerups

func adjust_powerup_position() -> void:
	for p in powerups.duplicate():
		match p.name:
			C.MUSHROOM, C.LIFE_MUSHROOM: adjust_mushroom_position(p)
			C.STAR: adjust_star_position(p)
			C.FIREBALL: adjust_fireball_position(p)


func adjust_mushroom_position(item) -> void:
	if item.state != C.REVEAL:
		item.rect.position.x += item.x_vel
		check_mushroom_x_collisions(item)
		item.rect.position.y += item.y_vel
		check_mushroom_y_collisions(item)
		delete_if_off_screen(item)


func _powerup_obstacles() -> Array:
	return [colliders, _entity_rects(bricks), _entity_rects(coin_boxes)]


func check_mushroom_x_collisions(item) -> void:
	var groups := _powerup_obstacles()
	for group in groups:
		var i := Physics.first_overlap_index(item.rect, group)
		if i >= 0:
			adjust_mushroom_for_collision_x(item, group[i])
			return


func check_mushroom_y_collisions(item) -> void:
	var groups := _powerup_obstacles()
	for group in groups:
		var i := Physics.first_overlap_index(item.rect, group)
		if i >= 0:
			adjust_mushroom_for_collision_y(item, group[i])
			return
	check_if_falling(item, groups[0])
	check_if_falling(item, groups[1])
	check_if_falling(item, groups[2])


func adjust_mushroom_for_collision_x(item, c: Rect2) -> void:
	if item.rect.position.x < c.position.x:
		item.rect.position.x = c.position.x - item.rect.size.x
		item.direction = C.LEFT
	else:
		item.rect.position.x = c.end.x
		item.direction = C.RIGHT


func adjust_mushroom_for_collision_y(item, c: Rect2) -> void:
	item.rect.position.y = c.position.y - item.rect.size.y
	item.state = C.SLIDE
	item.y_vel = 0


func adjust_star_position(star) -> void:
	if star.state == C.BOUNCE:
		star.rect.position.x += star.x_vel
		check_mushroom_x_collisions(star)
		star.rect.position.y += star.y_vel
		check_star_y_collisions(star)
		star.y_vel += star.gravity
		delete_if_off_screen(star)


func check_star_y_collisions(star) -> void:
	for group in _powerup_obstacles():
		var i := Physics.first_overlap_index(star.rect, group)
		if i >= 0:
			var c: Rect2 = group[i]
			if star.rect.position.y > c.position.y:
				star.rect.position.y = c.end.y
				star.y_vel = 0
			else:
				star.rect.position.y = c.position.y - star.rect.size.y
				star.start_bounce(-8)
			return


func check_if_falling(item, group: Array) -> void:
	item.rect.position.y += 1
	if Physics.first_overlap_index(item.rect, group) < 0 and item.state != C.JUMP:
		item.state = C.FALL
	item.rect.position.y -= 1


func adjust_fireball_position(fireball) -> void:
	if fireball.state == C.FLYING or fireball.state == C.BOUNCING:
		fireball.rect.position.x += fireball.x_vel
		check_fireball_x_collisions(fireball)
		fireball.rect.position.y += fireball.y_vel
		check_fireball_y_collisions(fireball)
		if fireball.state == C.BOUNCING:
			fireball.y_vel += fireball.gravity
	delete_if_off_screen(fireball)


func bounce_fireball(fireball) -> void:
	fireball.y_vel = -8
	fireball.x_vel = 15.0 if fireball.direction == C.RIGHT else -15.0
	fireball.state = C.BOUNCING


func _fireball_obstacles() -> Array:
	return colliders + _entity_rects(coin_boxes) + _entity_rects(bricks)


func check_fireball_x_collisions(fireball) -> void:
	if Physics.any_overlap(fireball.rect, _fireball_obstacles()):
		fireball.kill()
		_kill_and_move(fireball, dying)
		fireball.explode_transition()


func check_fireball_y_collisions(fireball) -> void:
	var ci := Physics.first_overlap_index(fireball.rect, _fireball_obstacles())
	var enemy := _first(fireball.rect, enemies)
	var shell := _first(fireball.rect, shells)
	if ci >= 0 and fireball.alive:
		fireball.rect.position.y = _fireball_obstacles()[ci].position.y - fireball.rect.size.y
		bounce_fireball(fireball)
	elif enemy != null:
		fireball_kill(fireball, enemy)
	elif shell != null:
		fireball_kill(fireball, shell)


func fireball_kill(fireball, enemy) -> void:
	SoundManager.sfx("kick")
	game_info[C.SCORE] += 100
	spawn_score(enemy.rect.get_center().x - viewport_x, enemy.rect.position.y, 100)
	fireball.kill()
	enemy.kill()
	_kill_and_move(enemy, dying)
	_kill_and_move(fireball, dying)
	enemy.start_death_jump(fireball.direction)
	fireball.explode_transition()


# ---------------------------------------------------------------- end game

func check_flag() -> void:
	if flag.state == C.BOTTOM_OF_POLE and mario.state == C.FLAGPOLE:
		mario.set_state_to_bottom_of_pole()


func check_for_mario_death() -> void:
	if mario.rect.position.y > C.SCREEN_HEIGHT and not mario.in_castle:
		mario.dead = true
		mario.x_vel = 0
		state = C.FROZEN
		game_info[C.MARIO_DEAD] = true
	if mario.dead:
		play_death_song()


func play_death_song() -> void:
	if death_timer == 0:
		death_timer = current_time
	elif current_time - death_timer > 3000:
		set_game_info_values()
		done = true


func set_game_info_values() -> void:
	if game_info[C.SCORE] > game_info[C.TOP_SCORE]:
		game_info[C.TOP_SCORE] = game_info[C.SCORE]
	if mario.dead:
		game_info[C.LIVES] -= 1
	if game_info[C.LIVES] == 0:
		next = C.GAME_OVER
		game_info[C.CAMERA_START_X] = 0
	elif not mario.dead:
		next = C.MAIN_MENU
		game_info[C.CAMERA_START_X] = 0
	elif overhead.time == 0:
		next = C.TIME_OUT
	else:
		if mario.rect.position.x > 3670 and game_info[C.CAMERA_START_X] == 0:
			game_info[C.CAMERA_START_X] = 3440
		next = C.LOAD_SCREEN


func check_if_time_out() -> void:
	if overhead.time <= 0 and not mario.dead and not mario.in_castle:
		state = C.FROZEN
		mario.start_death_jump(game_info)


func update_viewport() -> void:
	var third := viewport_x + float(C.SCREEN_WIDTH / 3)
	var mario_center := mario.rect.get_center().x
	var mario_right := mario.rect.end.x
	if mario.x_vel > 0 and mario_center >= third:
		var mult := 0.5 if mario_right < viewport_x + C.SCREEN_WIDTH / 2.0 else 1.0
		var new_x := viewport_x + mult * mario.x_vel
		viewport_x = min(LevelData.LEVEL_WIDTH - C.SCREEN_WIDTH, new_x)


func update_while_in_castle() -> void:
	update_scores()
	overhead.update(game_info)
	if overhead.state == C.END_OF_LEVEL:
		state = C.FLAG_AND_FIREWORKS
		flag_parts.append(FlagParts.CastleFlag.new(self, 8745, 322))
	_prune()


func update_flag_and_fireworks() -> void:
	update_scores()
	overhead.update(game_info)
	update_flag_parts()
	end_game()
	_prune()


func end_game() -> void:
	if flag_timer == 0:
		flag_timer = current_time
	elif current_time - flag_timer > 2000:
		set_game_info_values()
		next = C.GAME_OVER
		SoundManager.stop_music()
		done = true
