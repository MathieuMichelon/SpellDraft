extends "res://ffa/view.gd"

const Sim = preload("res://ffa/simulation.gd")
const Catalog = preload("res://ffa/draft.gd")
const PORT := 24721
var catalog = Catalog.new(JSON.parse_string(FileAccess.get_file_as_string("res://SpellDraft_V21.json")),0)
var sim
var state := {}
var slot := 0
var weapon := 0
var ores := true
var monsters_on := true
var online := false
var joined := false
var peers := {}
var ready_weapons := {}
var lobby_count := 0
var status := ""
var overlay := false
var folded := false
var jump := false
var roll := false
var suppress_fire := false
var frame := 0
var last_input := {}
var match_id := 0
@onready var ui = $HUD/Interface

func _ready() -> void:
	build(Sim.Terrain.new(catalog.data.arena))
	multiplayer.peer_connected.connect(connected)
	multiplayer.peer_disconnected.connect(disconnected)
	multiplayer.server_disconnected.connect(lost)
	multiplayer.connection_failed.connect(lost)
	multiplayer.connected_to_server.connect(func(): status="En attente de l’hôte…")

func solo() -> void:
	if online: return
	var selected = [catalog.mains[weapon]]
	for i in 4: selected.append(catalog.mains[(weapon+i+1)%4])
	start_round(selected,[false,true,true,true,true])

func start_round(selected: Array, bots: Array) -> void:
	match_id += 1
	sim = Sim.new(bodies,selected,bots,ores,monsters_on,randi())
	state = sim.snapshot()
	enter()

func enter() -> void:
	follow = slot
	camera_snap = true
	overview = false
	overlay = false
	folded = false
	roll = false
	jump = false
	suppress_fire = true
	ui.address.hide()
	render_world(state,0,joined)

func host(bind_ip := "*") -> void:
	if online: return
	var net := ENetMultiplayerPeer.new()
	if bind_ip!="*": net.set_bind_ip(bind_ip)
	if net.create_server(PORT,4)!=OK:
		status = "Port UDP %d indisponible" % PORT
		return
	multiplayer.server_relay = false
	multiplayer.multiplayer_peer = net
	online = true
	peers = {1:0}
	ready_weapons = {1:catalog.mains[weapon]}
	notify_lobby()

func join_room(ip: String) -> void:
	if online: return
	if not ip.is_valid_ip_address():
		status = "Indique l’adresse IP de l’hôte."
		return
	var net := ENetMultiplayerPeer.new()
	if net.create_client(ip,PORT)!=OK:
		status = "Connexion impossible"
		return
	online = true
	joined = true
	status = "Connexion…"
	multiplayer.multiplayer_peer = net

func connected(peer: int) -> void:
	if joined or not online: return
	if not state.is_empty() or peers.size()>=5:
		multiplayer.multiplayer_peer.disconnect_peer(peer)
		return
	for i in range(1,5):
		if not i in peers.values():
			peers[peer] = i
			assign.rpc_id(peer,i)
			break

func disconnected(peer: int) -> void:
	if not online or joined or not peers.has(peer): return
	if sim!=null: sim.bots[peers[peer]] = true
	peers.erase(peer)
	last_input.erase(peer)
	ready_weapons.erase(peer)
	if state.is_empty(): notify_lobby()

func notify_lobby() -> void:
	lobby_count = ready_weapons.size()
	status = "Salon privé   •   %d / 5 prêts   •   UDP %d" % [lobby_count,PORT]
	lobby.rpc(lobby_count,ores,monsters_on)
	if lobby_count!=5: return
	var selected = ["","","","",""]
	for id in peers: selected[peers[id]] = ready_weapons[id]
	start_round(selected,[false,false,false,false,false])
	new_match.rpc(match_id)

@rpc("authority","call_remote","reliable")
func assign(index: int) -> void:
	slot = index
	ready_for_game.rpc_id(1,catalog.mains[weapon])

@rpc("authority","call_remote","reliable")
func lobby(n: int, ore: bool, mobs: bool) -> void:
	lobby_count = n
	ores = ore
	monsters_on = mobs
	status = "Salon privé   •   %d / 5 prêts" % n

@rpc("any_peer","call_remote","reliable")
func ready_for_game(id: String) -> void:
	var sender := multiplayer.get_remote_sender_id()
	if joined or not peers.has(sender) or not state.is_empty() or not id in catalog.mains: return
	ready_weapons[sender] = id
	notify_lobby()

@rpc("authority","call_remote","reliable")
func new_match(number: int) -> void:
	match_id = number
	state = {}
	status = "La carrière se prépare…"

func lost() -> void:
	back()
	status = "Connexion à l’hôte interrompue."

func back() -> void:
	if online:
		online = false
		multiplayer.multiplayer_peer.close()
		multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	joined = false
	slot = 0
	match_id = 0
	peers.clear()
	ready_weapons.clear()
	last_input.clear()
	state = {}
	sim = null
	overlay = false
	ui.network = false
	status = ""
	menu_view()

@rpc("any_peer","call_remote","unreliable_ordered",1)
func command(number: int, direction: Vector2, aim: Vector2, shooting: bool, walking: bool, mining: bool) -> void:
	var sender := multiplayer.get_remote_sender_id()
	if sim==null or match_id!=number or not peers.has(sender) or not direction.is_finite() or not aim.is_finite(): return
	var c = sim.controls[peers[sender]]
	c.move = direction.limit_length(1)
	c.aim = aim.normalized() if aim.length_squared()>0.01 else Vector2.UP
	c.shoot = shooting
	c.walk = walking
	c.mine = mining
	last_input[sender] = frame

@rpc("any_peer","call_remote","reliable")
func action(number: int, key: String, token: int) -> void:
	var sender := multiplayer.get_remote_sender_id()
	if sim==null or match_id!=number or not peers.has(sender): return
	var i = peers[sender]
	if key in ["jump","roll"]:
		if sim.countdown<=0 and not sim.model.roster[i].dead: sim.controls[i][key] = true
	else: sim.choose(i,token,key)

func select_card(id: String) -> void:
	if state.is_empty() or overlay: return
	var p = state.players[slot]
	if joined: action.rpc_id(1,match_id,id,p.token)
	else: sim.choose(slot,p.token,id)
	suppress_fire = true

@rpc("authority","call_remote","unreliable_ordered",2)
func update_world(number: int, packet: PackedByteArray) -> void:
	if not joined or number!=match_id: return
	var data = bytes_to_var(packet.decompress_dynamic(524288,FileAccess.COMPRESSION_GZIP))
	if not data is Dictionary: return
	var first := state.is_empty()
	state = data
	if first: enter()

func send_world() -> void:
	for peer in peers:
		if peer==1: continue
		var connection = multiplayer.multiplayer_peer.get_peer(peer)
		if connection==null or connection.get_state()!=ENetPacketPeer.STATE_CONNECTED: continue
		# L'offre de draft est privée et le client ne transmet que son choix.
		var packet = state.duplicate()
		var roster := []
		for p in state.players:
			var view = p.duplicate()
			for k in ["slows","lock","queue","promised","prev"]: view.erase(k)
			if p.id!=peers[peer]: view.offer = []
			roster.append(view)
		packet.players = roster
		update_world.rpc_id(peer,match_id,var_to_bytes(packet).compress(FileAccess.COMPRESSION_GZIP))

func aim_vector() -> Vector2:
	var cursor = get_viewport().get_mouse_position()
	var world = Plane(Vector3.UP,0).intersects_ray($Camera.project_ray_origin(cursor),$Camera.project_ray_normal(cursor))
	if world==null: return Vector2.UP
	var aim = state.players[slot].pos.direction_to(Vector2(world.x,world.z))
	return Vector2.UP if aim==Vector2.ZERO else aim

func watch_next() -> void:
	for i in range(1,6):
		var next = (follow+i)%5
		if not state.players[next].dead:
			follow = next
			camera_snap = true
			return

func _physics_process(delta: float) -> void:
	if state.is_empty(): return
	frame += 1
	if not state.winners.is_empty():
		if online and not joined and frame%30==0: send_world()
		return
	if overlay and not online: return
	if state.players[slot].lives==0 and state.players[follow].dead: watch_next()
	var c = Sim.neutral()
	if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): suppress_fire = false
	if not overlay and not state.players[slot].dead and state.countdown<=0:
		var dir = bodies[slot].movement()
		c.move = Vector2(dir.x,dir.z)
		c.aim = aim_vector()
		c.walk = Input.is_key_pressed(KEY_SHIFT)
		c.mine = Input.is_key_pressed(KEY_F)
		c.jump = jump
		c.roll = roll
		c.shoot = not suppress_fire and not ui.over_button() and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	jump = false
	roll = false
	if joined:
		if frame%2==0: command.rpc_id(1,match_id,c.move,c.aim,c.shoot,c.walk,c.mine)
		if c.jump: action.rpc_id(1,match_id,"jump",0)
		if c.roll: action.rpc_id(1,match_id,"roll",0)
		return
	sim.controls[0] = c
	for id in last_input:
		if peers.has(id) and frame-last_input[id]>18: sim.controls[peers[id]] = Sim.neutral()
	sim.tick(delta)
	state = sim.snapshot()
	if online and (frame%3==0 or not state.winners.is_empty()): send_world()

func _process(delta: float) -> void:
	render_world(state,delta,joined)
	ui.queue_redraw()
