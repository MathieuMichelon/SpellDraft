extends CharacterBody3D

const Shapes = preload("res://shapes.gd")
const ROLL_TIME := 0.34
const RECHARGE := 1.15
const BOUNDARY := 9.18
const WALK := 3.25
const RUN := 6.35
const GRAVITY := 22.0
const JUMP := 8.6

var art := Shapes.new()
var facing := Vector3(0.38,0,0.925).normalized()
var roll_left := 0.0
var cooldown := 0.0
var jump_buffer := 0.0
var roll_buffer := 0.0
# Paramètres temporaires pilotés par la manche. Les réglages du prototype restent les valeurs par défaut.
var terrain
var pace := 1.0
var agility := 1.0
var reserve := false
var extra_charge := 0
var last_roll := -1.0
var double_jump := false
var second_ready := false
var phase := 0.0
var time := 0.0
var pivot: Node3D
var torso: Node3D
var feet: Array[Node3D] = []
var staff: Node3D
var arms: Array[Node3D] = []
var scarf: Node3D
var hat: Node3D
var stride := 0.0
var lean := 0.0
var marker: Node3D
var trail_clock := 0.0

func _ready() -> void:
	pivot = art.group(self,Vector3.UP*0.86)
	torso = art.group(pivot,Vector3.DOWN*0.86)
	marker = art.group(self,Vector3.UP*0.035)
	art.tube(marker,Vector3.ZERO,0.56,0.56,0.008,"+131d427b",40)
	art.hoop(marker,Vector3.ZERO,0.66,0.033,"+9ffff9")
	for side in [-1,1]:
		var foot := art.group(torso,Vector3(side*0.18,0.34,0))
		art.ball(foot,Vector3(0,-0.19,0.06),Vector3(0.14,0.14,0.21),"281932")
		art.tube(foot,Vector3(0,-0.07,0),0.105,0.115,0.29,"532f39")
		feet.append(foot)
		var arm = art.group(torso,Vector3(side*0.38,0.95,0))
		arms.append(arm)
		art.ball(arm,Vector3(0,-0.16,0.01),Vector3(0.15,0.24,0.17),"443389")
		art.ball(arm,Vector3(side*0.04,-0.27,0.13),Vector3(0.12,0.125,0.13),"753f32")
	art.tube(torso,Vector3.UP*0.69,0.44,0.27,0.72,"4936ae")
	art.tube(torso,Vector3.UP*0.355,0.45,0.44,0.073,"e7ac49")
	art.tube(torso,Vector3.UP*0.7,0.38,0.36,0.12,"542638")
	art.ball(torso,Vector3(0,0.7,0.37),Vector3(0.09,0.086,0.04),"ffcb55")
	art.ball(torso,Vector3.UP*1.25,Vector3(0.39,0.41,0.36),"18162c")
	for side in [-1,1]:
		art.ball(torso,Vector3(side*0.137,1.28,0.34),Vector3(0.057,0.092,0.044),"+fff5ae")
	art.tube(torso,Vector3.UP*1.01,0.39,0.43,0.17,"f45c31")
	art.tube(torso,Vector3.UP*1.08,0.43,0.43,0.065,"ffb43c")
	scarf = art.tube(torso,Vector3(-0.15,0.82,-0.44),0.12,0.1,0.75,"f35a32",5)
	scarf.rotation = Vector3(0.94,0,-0.32)
	hat = art.group(torso,Vector3.UP*1.49)
	hat.name = "Chapeau"
	hat.rotation.x = -0.38
	art.tube(hat,Vector3.ZERO,0.77,0.74,0.064,"f0ac48",16)
	art.tube(hat,Vector3.UP*0.075,0.764,0.41,0.125,"392181",16)
	art.facets(hat,[[Vector3.UP*0.12,0.46],[Vector3(-0.035,0.48,0),0.27],[Vector3(-0.21,0.76,0),0.115],[Vector3(-0.51,0.71,0.03),0.002]],["6950ce","5741bb","463191","5034a3"],12)
	art.tube(hat,Vector3.UP*0.215,0.46,0.395,0.13,"df652c")
	art.ball(hat,Vector3(0,0.23,0.44),Vector3(0.115,0.12,0.068),"ffd85e")
	art.ball(hat,Vector3(0,0.23,0.492),Vector3(0.077,0.084,0.04),"+55fff5")
	art.ball(hat,Vector3(-0.51,0.71,0.03),Vector3.ONE*0.067,"ffcf55")
	staff = art.group(arms[0],Vector3(-0.12,-0.22,0.16))
	art.tube(staff,Vector3.ZERO,0.037,0.048,1.34,"743728",7)
	art.tube(staff,Vector3.UP*0.62,0.07,0.146,0.18,"ffbb4e",7)
	art.facets(staff,[[Vector3.UP*0.69,0.02],[Vector3.UP*0.91,0.15],[Vector3.UP*1.14,0.001]],["27ceff","73fff7","2af5df"],5)
	staff.rotation.z = 0.24
	pivot.rotation.y = atan2(facing.x,facing.z)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_SPACE: jump_buffer = 0.14
			KEY_E: roll_buffer = 0.12
			KEY_R: reset()
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
		roll_buffer = 0.12

func reset() -> void:
	extra_charge = 0
	last_roll = -1
	second_ready = false
	position = Vector3.ZERO
	velocity = Vector3.ZERO
	roll_left = 0.0
	cooldown = 0.0
	roll_buffer = 0.0
	jump_buffer = 0.0
	facing = Vector3(0,0,1)

func movement() -> Vector3:
	var x := int(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - int(Input.is_key_pressed(KEY_Q) or Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
	var z := int(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)) - int(Input.is_key_pressed(KEY_Z) or Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))
	return Vector3(x,0,z).normalized()

func _physics_process(delta: float) -> void:
	step(delta,movement(),Input.is_key_pressed(KEY_SHIFT))

func step(delta: float, direction: Vector3, walking: bool) -> void:
	time += delta
	cooldown = maxf(0,cooldown-delta*agility)
	if cooldown==0 and extra_charge>0:
		extra_charge = 0
		cooldown = RECHARGE
	var grounded := is_on_floor()
	if roll_left <= 0 and direction != Vector3.ZERO:
		facing = direction
	if grounded: second_ready = double_jump
	if roll_left <= 0:
		if grounded and roll_buffer > 0 and time-last_roll>=0.55 and (cooldown <= 0 or (reserve and extra_charge==0)):
			roll_left = ROLL_TIME
			last_roll = time
			if cooldown>0: extra_charge = 1
			else: cooldown = RECHARGE
			roll_buffer = 0
			jump_buffer = 0
		elif jump_buffer > 0 and (grounded or second_ready):
			if not grounded: second_ready = false
			velocity.y = JUMP
			jump_buffer = 0
			pulse()
	jump_buffer = maxf(0,jump_buffer-delta)
	roll_buffer = maxf(0,roll_buffer-delta)
	var speed := (WALK if walking else RUN)*pace
	var horizontal := Vector3(velocity.x,0,velocity.z)
	if roll_left > 0:
		var duration := minf(roll_left,delta)
		horizontal = facing * (9.5+5.0*roll_left/ROLL_TIME) * duration/delta
		roll_left = maxf(0,roll_left-delta)
		trail_clock -= delta
		if trail_clock <= 0:
			trail_clock = 0.048
			pulse(true)
	else:
		horizontal = horizontal.move_toward(direction*speed,delta*(52 if grounded else 22))
	velocity = horizontal + Vector3.UP*(velocity.y-GRAVITY*delta)
	move_and_slide()
	var flat := Vector3(position.x,0,position.z)
	if terrain:
		var result: Vector2 = terrain.clamp_point(Vector2(position.x,position.z))
		var delta_pos := Vector3(result.x-position.x,0,result.y-position.z)
		if delta_pos.length_squared()>0.0000001:
			position += delta_pos
			var inward := delta_pos.normalized()
			velocity -= inward*minf(0,velocity.dot(inward))
	elif flat.length() > BOUNDARY:
		var normal := flat.normalized()
		position = normal * BOUNDARY + Vector3.UP*position.y
		velocity -= normal*maxf(0,velocity.dot(normal))
	if not grounded and is_on_floor() and time>0.1:
		pulse()
	animate_body(delta,horizontal.length() if direction != Vector3.ZERO else 0.0)

func animate_body(delta: float, speed: float) -> void:
	var airborne := position.y>0.04 if terrain else not is_on_floor()
	phase += delta*speed*2.35
	stride = sin(phase)*minf(1,speed/4.0)
	var spin := 1.0-roll_left/ROLL_TIME
	var tuck := sin(PI*spin)
	pivot.rotation.y = lerp_angle(pivot.rotation.y,atan2(facing.x,facing.z),1.0 if roll_left>0 else 1.0-exp(-22*delta))
	pivot.rotation.x = TAU*spin if roll_left>0 else 0.0
	pivot.scale = Vector3.ONE*(1.0-0.35*tuck)
	torso.position.y = -0.86 + (0.02*sin(time*3) if speed==0 else absf(stride)*0.084)
	lean = 0.16*tuck + 0.017*speed
	torso.rotation.x = lean
	staff.rotation.x = 0.15 + stride*0.21
	for i in 2:
		var signum := 1 if i==0 else -1
		feet[i].rotation.x = signum*(0.62 if airborne else stride*0.87)
		feet[i].position.y = 0.34 + (0.09 if airborne else 0.0)
	marker.position.y = 0.035-position.y
	marker.scale = Vector3.ONE*(1.0+position.y*0.13)

func pulse(small := false) -> void:
	var ring := art.hoop(get_parent(),Vector3(position.x,0.05,position.z),0.46,0.047,"+83fff2")
	ring.material_override = ring.material_override.duplicate()
	ring.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var tween := ring.create_tween().set_parallel()
	tween.tween_property(ring,"scale",Vector3.ONE*(0.1 if small else 2.8),0.32)
	tween.tween_property(ring.material_override,"albedo_color:a",0.0,0.32)
	tween.chain().tween_callback(ring.queue_free)

# Poses additives dans le repère du personnage. Le corps physique reste inchangé.
func pose(role: int, clock: float, attack: float, ultimate: float, hurt: float, mining: bool) -> void:
	var wind = [0.09,0.18,0.5,0.26,0.11][role]
	var lift = smoothstep(0.0,wind,attack)*(1.0-smoothstep(wind,wind+0.29,attack))
	var release = smoothstep(wind*0.68,wind+0.045,attack)*(1.0-smoothstep(wind+0.08,wind+0.32,attack))
	var charge = sin(PI*clampf(ultimate/0.85,0,1))
	var recoil = sin(PI*clampf(hurt/0.23,0,1))
	var sway = sin(clock*2.7)
	var pick = sin(clock*16.0)*0.46 if mining else 0.0
	var a = arms[0]
	var b = arms[1]
	a.rotation = Vector3(0.26*stride+0.06*sway-pick,0,-0.09)
	b.rotation = Vector3(-0.34*stride-0.09*sway-pick,0,0.09)
	var twist = 0.0
	var bend = 0.0
	match role:
		0:
			twist = -0.5*lift+0.9*release
			a.rotation.x += -1.05*lift+0.78*release
			a.rotation.z -= 0.45*lift
			b.rotation.x -= release*1.35
			bend = 0.25*release-0.14*lift
		1:
			twist = -1.36*lift+2.42*release
			a.rotation += Vector3(-1.48*lift+0.84*release,0,-lift)
			b.rotation.x += 0.68*release
			bend = 0.37*release
			if ultimate<1.38:
				twist += TAU*3*smoothstep(0,1.38,ultimate)
				a.rotation.z -= 1.18
		2:
			a.rotation.x -= lift*1.54
			b.rotation.x -= lift*1.54
			a.rotation.z -= 0.62*lift-0.8*release
			b.rotation.z += 0.62*lift-0.8*release
			bend = -0.18*lift+0.38*release
		3:
			a.rotation.x -= 0.48*lift
			b.rotation.z += lift*0.64
			twist = -0.65*lift+1.25*release
			bend = -0.23*lift+0.45*release
		4:
			a.rotation.x -= 0.7*lift
			b.rotation.x -= 1.48*lift-0.9*release
			b.rotation.z += 0.65*lift
			twist = -0.77*lift+0.44*release
			bend = -0.2*release
	a.rotation.z -= 1.2*charge
	b.rotation.z += 1.2*charge
	torso.rotation = Vector3(lean+bend+pick*0.4-recoil*0.32,twist,0.04*sway+0.19*recoil)
	hat.rotation = Vector3(-0.38+0.05*sway-bend*0.6,0,-twist*0.045)
	scarf.rotation = Vector3(0.94+absf(stride)*0.39+0.09*sin(8*clock),-0.5*sin(5*clock)-0.25*twist,-0.32)
	staff.rotation.x = 0.15+stride*0.21+1.17*release
