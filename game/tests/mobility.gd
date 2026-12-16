extends SceneTree

var failed := false

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failed = true
	else:
		print("OK  ",message)

func _initialize() -> void:
	call_deferred("exercise")

func exercise() -> void:
	var arena = load("res://arena.tscn").instantiate()
	root.add_child(arena)
	var hero = arena.get_node("Mage")
	var hud = arena.get_node("HUD/Interface")
	hero.set_physics_process(false)
	var dt := 1.0/60
	await physics_frame
	hero.step(dt,Vector3.ZERO,false)
	check(hero.is_on_floor(),"Départ au sol")
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		var frame := root.get_texture().get_image()
		frame.save_png(ProjectSettings.globalize_path("res://../.local/arena.png"))
	hero.jump_buffer = 0.1
	var peak := 0.0
	for i in 60:
		await physics_frame
		hero.step(dt,Vector3.RIGHT,false)
		peak = maxf(peak,hero.position.y)
		if i==16:
			check(absf(hero.marker.global_position.y-0.035)<0.02,"Repère de réception au sol")
			hero.jump_buffer = 0.1
	check(peak>1.5 and peak<1.8 and hero.is_on_floor(),"Saut simple, retour au sol")
	check(hero.position.x>5 and hero.position.x<6.5,"Course")
	hero.reset()
	for i in 30:
		await physics_frame
		hero.step(dt,Vector3.FORWARD,true)
	check(-hero.position.z>1.4 and -hero.position.z<1.7,"Marche")
	hero.reset()
	hero.roll_buffer = 0.1
	for i in 27:
		await physics_frame
		hero.step(dt,Vector3.LEFT if i==0 else Vector3.ZERO,false)
	check(hero.position.x < -3.8 and hero.position.x > -5.2,"Roulade directionnelle")
	hero.roll_buffer = 0.1
	hero.step(dt,Vector3.ZERO,false)
	check(hero.cooldown>0 and hero.roll_left==0,"Recharge")
	for i in 72:
		await physics_frame
		hero.step(dt,Vector3.LEFT,false)
	check(is_equal_approx(hero.position.x,-hero.BOUNDARY) and hero.is_on_floor(),"Bord de l’arène")
	hud.set_pause(true)
	check(paused,"Pause")
	hud.set_pause(false)
	hero.reset()
	check(hero.position==Vector3.ZERO and hero.cooldown==0,"Retour au centre")
	quit(1 if failed else 0)
