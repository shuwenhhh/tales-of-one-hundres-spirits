extends SceneTree

const OUTPUT: String = "res://art_review/chapter2/petal_only/"
var game

func _initialize() -> void:
	call_deferred("run")

func capture(file_name: String) -> void:
	game.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OUTPUT+file_name+".png")

func run() -> void:
	seed(2197)
	DirAccess.make_dir_recursive_absolute(OUTPUT)
	var lab = load("res://scenes/vine_attack_lab.tscn").instantiate()
	root.add_child(lab)
	lab.set_process(false)
	lab.caption.hide()
	game = lab.game
	for pattern: String in ["stream", "fan", "air"]:
		lab.pattern = pattern
		lab.set_pose(0.3 if pattern != "air" else 0.65)
		await capture(pattern+"-charge")
		lab.set_pose(1.1 if pattern != "air" else 1.5)
		await capture(pattern+"-release")
		lab.set_pose(1.5 if pattern != "air" else 1.8)
		await capture(pattern+"-trails")
	game.boss_fall.free()
	lab.free()
	print("PETAL BATTLE CAPTURED: "+OUTPUT)
	quit()
