extends SceneTree

var game
var submitted := false
var jumped := false
var airborne := false
var started: int
var index: int

func _initialize() -> void:
	call_deferred("run_test")

func run_test() -> void:
	started = Time.get_ticks_msec()
	index = int(OS.get_cmdline_user_args()[0])
	game = load("res://ffa/quarry.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.weapon = index%4
	if index==0:
		game.host("127.0.0.1")
	else:
		game.join_room("127.0.0.1")
	while Time.get_ticks_msec()-started<25000:
		await physics_frame
		if game.state.is_empty(): continue
		var s = game.state
		var me = s.players[game.slot]
		if index==0 and s.time>0.1 and not submitted:
			for i in 5: game.sim.grant(i,100)
			submitted = true
		if me.offer.size()>0 and not jumped:
			game.select_card(me.offer[0])
			game.jump = true
			jumped = true
		if me.y>0.5: airborne = true
		if index!=0 and s.time>=2.0 and airborne and me.choices==0 and me.picked==1 and me.equipped[0]==game.catalog.mains[index%4]:
			print("CLIENT OK ",game.slot," ",me.equipped," ",me.ranks)
			game.back()
			quit()
			return
		if index==0 and s.time>2.8 and s.players.all(func(p):return p.picked==1):
			print("HOST OK ",s.players.map(func(p):return p.picked))
			game.back()
			quit()
			return
	push_error("Échec réseau %s %s" % [index,game.status])
	quit(1)
