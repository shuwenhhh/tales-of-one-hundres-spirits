extends SceneTree

const LANG = preload("res://scripts/lang.gd")
const STORY = preload("res://scripts/wisteria_story.gd")
var checks: int = 0
var failures: int = 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)

func key(game: Node, code: Key) -> void:
	var event: InputEventKey = InputEventKey.new()
	event.physical_keycode = code
	event.pressed = true
	game._unhandled_key_input(event)

func run() -> void:
	LANG.code = "zh"
	root.size = Vector2i(960, 540)
	var game = load("res://chapter2.tscn").instantiate()
	game.test_mode = true
	root.add_child(game)
	game.set_process(false)
	game.set_physics_process(false)
	game.x = game.boss_x-100.0
	game.meet_wisteria()
	check(game.phase == "explore", "Cannot meet the spirit before opening her book")
	game._physics_process(0.016)
	check(game.phase == "explore", "Walking to the well alone cannot bypass the book")
	game.x = game.poem_book.BOOK_RECT.get_center().x
	game.y = game.FLOOR
	game._process(0.05)
	check(game.poem_book.try_open(game.poem_book.BOOK_RECT.get_center()), "The visible poetry book opens near Xiaoyu")
	game.meet_wisteria()
	check(game.phase == "explore", "No confrontation while the poem is still open")
	game.poem_book.close_book()
	check(game.phase == "explore", "Closing the book does not start a remote fight")
	game.x = game.boss_x-100.0
	game._physics_process(0.016)
	check(game.phase == "dialogue" and game.after_lines == "battle", "After reading, approaching the spirit starts the confrontation")
	check(game.lines == STORY.OPENING, "Opening is the approved short confrontation")
	check(game.hp == game.MAX_PLAYER_HP and game.grief == game.MAX_GRIEF, "No damage before the conversation ends")
	check(game.story_memories.current_key.is_empty(), "Opening contains no backstory illustrations")
	key(game, KEY_E)
	check(game.line == 0 and game.dialogue_box.complete(), "First continue reveals the line without skipping it")
	key(game, KEY_E)
	check(game.line == 1 and game.dialogue_box.text == "你为什么偷看我的诗？", "Second continue reveals the accusation")
	for raw: String in STORY.OPENING:
		check(STORY.memory_for(raw).is_empty(), "No recollection for an opening line")
	while game.phase == "dialogue":
		game.dialogue_box.reveal_or_continue()
		key(game, KEY_E)
	check(game.phase == "battle" and game.boss_state == "opening_retreat", "Confrontation leads into the existing safe battle opening")
	game.grief = 1
	game.boss_state = "rest"
	game.apply_boss_hit()
	check(game.phase == "settling", "Final hit still settles the fight before the story")
	for step in 240:
		game._process(1.0/60.0)
		game._physics_process(1.0/60.0)
		if game.phase == "dialogue":
			break
	check(game.phase == "dialogue" and game.after_lines == "peace", "Victory starts the recollection conversation")
	check(game.lines == STORY.AFTER, "Post-battle copy matches the approved story without merged cues")
	for locale: String in ["zh", "en"]:
		LANG.code = locale
		for i in STORY.AFTER.size():
			game.line = i
			game.show_story_line()
			game.dialogue_box.reveal_or_continue()
			game._process(0.5)
			await process_frame
			await process_frame
			check(game.story_memories.current_key == STORY.memory_for(STORY.AFTER[i]), "Correct image in %s at line %d" % [locale, i])
			check(game.dialogue_box.body_label.get_content_height() <= game.dialogue_box.body_label.size.y, "Readable text fits in %s at line %d" % [locale, i])
			if locale == "en":
				check(not LANG.has_cjk(game.dialogue_box.text), "English story has a translation at line %d" % i)
	game.line = 3
	game.show_story_line()
	game._process(0.2)
	var progress: float = game.story_memories.blend
	game.paused = true
	game._process(1.0)
	check(not game.story_memories.on and game.story_memories.blend == progress, "Pause hides and freezes the illustration")
	game.paused = false
	game._process(0.2)
	check(game.story_memories.on and game.story_memories.blend > progress, "Illustration returns after pause")
	for art: Texture2D in [game.story_memories.WRITING, game.story_memories.WELL]:
		var picture: Image = art.get_image()
		check(picture.get_pixel(0, 0).a == 0.0 and picture.get_pixel(picture.get_width()-1, picture.get_height()-1).a == 0.0, "Illustration has transparent corners")
		check(picture.get_used_rect().has_area(), "Illustration contains visible painted content")
	game.line = STORY.AFTER.size()-1
	game.next_line()
	game._process(0.5)
	check(game.phase == "peace" and game.memory and not game.story_memories.on, "Ending returns to the garden and records the memory")
	LANG.code = "zh"
	game.x = game.boss_x-80.0
	key(game, KEY_E)
	check(game.lines == STORY.AGAIN and game.after_lines == "peace", "Repeat conversation uses the gentle new ending")
	if not game.boss_fall.is_inside_tree():
		game.boss_fall.free()
	game.free()
	await process_frame
	print("WISTERIA STORY: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
