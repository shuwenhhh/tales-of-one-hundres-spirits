extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var game = load("res://chapter2.tscn").instantiate()
	game.test_mode = true
	root.add_child(game)
	game.set_process(false)
	game.set_physics_process(false)
	var book = game.poem_book
	var point: Vector2 = book.BOOK_RECT.get_center()
	game.x = 400.0
	game._process(0.1)
	assert(not book.try_open(point), "Cannot read from across the courtyard")
	game.x = point.x
	game.y = game.FLOOR
	game._process(0.5)
	assert(book.page_clock > 0.0, "Approach starts page movement")
	assert(not book.try_open(Vector2(550, 300)), "Click must hit the book")
	var click: InputEventMouseButton = InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = point
	game._unhandled_input(click)
	assert(book.opened and book.visible, "Click opens readable poem")
	assert(book.POEM == ["紫藤挂云木，", "花蔓宜阳春。", "密叶隐歌鸟，", "香风留美人"], "Poem matches user text")
	var original_x: float = game.x
	var original_hp: int = game.hp
	var original_clock: float = game.encounter_clock
	game._physics_process(1.0)
	assert(game.x == original_x and game.hp == original_hp and game.encounter_clock == original_clock, "Reading freezes gameplay")
	var key: InputEventKey = InputEventKey.new()
	key.pressed = true
	key.physical_keycode = KEY_ESCAPE
	book._input(key)
	assert(not book.opened and not game.paused, "Escape closes poem without opening pause menu")
	game._physics_process(0.1)
	assert(game.encounter_clock > original_clock, "Gameplay resumes after closing")
	game._process(0.01)
	assert(book.try_open(point), "Poem can be reopened")
	click.position = Vector2(400, 280)
	book._input(click)
	assert(book.opened, "Click inside page keeps poem open")
	click.position = Vector2(40, 200)
	book._input(click)
	assert(not book.opened, "Click outside closes poem")
	game.paused = true
	game._process(0.1)
	assert(not book.try_open(point), "Paused game cannot open poem")
	game.paused = false
	game.inventory.opened = true
	game._process(0.1)
	assert(not book.try_open(point), "Inventory and poem cannot overlap")
	game.inventory.opened = false
	game.y = game.FLOOR - 80
	game._process(0.1)
	assert(not book.try_open(point), "Must be on ground near the book")
	game.y = game.FLOOR
	game.phase = "battle"
	game.battle_elapsed = 3.0
	game._process(0.1)
	assert(book.try_open(point), "Nearby book remains readable in battle")
	var elapsed: float = game.battle_elapsed
	game._physics_process(2.0)
	assert(game.battle_elapsed == elapsed and game.hp == original_hp, "Combat cannot advance while reading")
	book.close_book()
	game.free()
	print("POEM BOOK OK — approach, click, exact poem, pause, close, reopen, safe battle reading")
	quit()
