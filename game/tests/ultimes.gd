extends SceneTree

var game
var failed := false
var capture := false
var movie := false
var caption: Control
var clip := 0
var step := 0

func caption_draw() -> void:
	var size = caption.size
	var c = game.Classes.LIST[clip]
	var col = Color(c.color)
	var font = game.ui.font
	var title = game.ui.title
	var bar = Rect2(0,size.y-105,size.x,105)
	caption.draw_rect(bar,Color("0c1226ef"))
	caption.draw_rect(Rect2(0,bar.position.y,size.x,2),Color(col,0.5))
	caption.draw_rect(Rect2(0,bar.position.y,size.x*(clip+step/180.0)/5,3),col)
	var start = Vector2(48,size.y-65)
	caption.draw_string(font,start,"SPELLDRAFT     /     0%d     •     %s" % [clip+1,c.name.to_upper()],HORIZONTAL_ALIGNMENT_LEFT,-1,16,col)
	caption.draw_string(title,start+Vector2(0,42),game.Classes.ULTIMATES[clip][0],HORIZONTAL_ALIGNMENT_LEFT,-1,33,Color("fff2db"))
	caption.draw_string(font,Vector2(size.x-461,size.y-45),c.talent+"     +     "+game.catalog.cards[c.pool[0]].name,HORIZONTAL_ALIGNMENT_RIGHT,413,19,Color("f7f5ff"))
	if step>163:
		caption.draw_rect(Rect2(Vector2.ZERO,size),Color("0b1122",smoothstep(163,180,step)))

func _initialize() -> void:
	call_deferred("run_test")

func check(ok: bool, msg: String) -> void:
	if not ok:
		failed = true
		push_error(msg)
	else:
		print("OK  ",msg)

func run_test() -> void:
	capture = "--capture" in OS.get_cmdline_user_args()
	movie = "--reel" in OS.get_cmdline_user_args()
	game = load("res://ffa/quarry.tscn").instantiate()
	root.add_child(game)
	game.ui.set_process_input(false)
	await process_frame
	game.set_physics_process(false)
	game.ui.press("build")
	game.ui.press("preset")
	game.ui.press("train")
	game.ui.clean_view = movie
	if movie:
		game.ui.hide()
		caption = Control.new()
		game.get_node("HUD").add_child(caption)
		caption.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		caption.draw.connect(caption_draw)
	check(game.practice and game.state.players[0].energy==100,"Essai libre et ultime prêt")
	for i in 5:
		if i>0: game.ui._input(key_event(KEY_T))
		var sim = game.sim
		var p = sim.model.roster[0]
		var cmd = sim.controls[0]
		var damage = false
		var triggered = false
		var ticks = 180
		if i==0: sim.draft.acquire(p,"crater")
		if i==2 and not movie: sim.draft.acquire(p,"ghost")
		for j in ticks:
			cmd.aim = Vector2.UP.rotated((-0.81 if i==1 else 0.0)+sin(j*0.042)*0.065)
			cmd.shoot = j>4 and (j<53 or j>=130)
			cmd.move = Vector2.UP if j<17 else Vector2.ZERO
			if j==57: game.ui._input(key_event(KEY_R))
			cmd.ultimate = game.ultimate
			game.ultimate = false
			if j==122 and i==0: cmd.jump = true
			if j==138 and i!=0: cmd.roll = true
			sim.tick(1.0/60)
			if p.ult_time>0 and p.energy<5: triggered = true
			if j==175 and i==0: check(sim.combat.hazards.any(func(h):return h.kind=="wave"),"Chute de titan")
			if sim.model.roster.any(func(q):return q.id>0 and q.hp<q.max_hp): damage = true
			if j%2==1:
				game.state = sim.snapshot()
				if movie:
					clip = i
					step = j
					caption.queue_redraw()
				if movie or capture:
					await process_frame
					await RenderingServer.frame_post_draw
					if capture and j in [29,79,99,117]:
						root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../.local/ult%d-%d.png" % [i,j]))
				elif j%10==1: await physics_frame
		check(triggered and damage and p.class_id==i,"Ultime et attaque de "+game.Classes.LIST[i].name)
		check(sim.model.number==1 and not sim.model.round_over and not sim.model.ended,"Aucun score en essai libre")
	game.back()
	check(not game.practice and game.state.is_empty(),"Sortie du mode libre")
	quit(1 if failed else 0)

func key_event(code) -> InputEventKey:
	var e = InputEventKey.new()
	e.keycode = code
	e.pressed = true
	return e
