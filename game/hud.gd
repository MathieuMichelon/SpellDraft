extends Control

const INK := Color("0d1226ed")
const GOLD := Color("f6cd81")
const IVORY := Color("fff3db")
const MINT := Color("76f2e7")
var title := SystemFont.new()
var font := SystemFont.new()
var paused := false
var hover := false
@onready var player = $"../../Mage"

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	title.font_names = PackedStringArray(["Georgia","Cambria"])
	title.font_weight = 700
	font.font_names = PackedStringArray(["Segoe UI","Arial"])
	font.font_weight = 600

func pause_rect() -> Rect2:
	return Rect2(size.x-74,24,50,48)

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			set_pause(not paused)
		elif event.keycode == KEY_F11:
			var win := get_window()
			win.mode = Window.MODE_WINDOWED if win.mode==Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
		elif paused and event.keycode==KEY_R:
			player.reset()
			set_pause(false)
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		if paused or pause_rect().has_point(event.position):
			set_pause(not paused)

func set_pause(value: bool) -> void:
	paused = value
	get_tree().paused = value
	queue_redraw()

func _process(_delta: float) -> void:
	var over := pause_rect().has_point(get_local_mouse_position())
	if hover!=over or player.cooldown>0 or not paused:
		hover = over
		queue_redraw()

func panel(rect: Rect2, fill: Color, edge: Color, radius: int) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.set_corner_radius_all(radius)
	style.border_color = edge
	style.set_border_width_all(1)
	draw_style_box(style,rect)

func label(at: Vector2, value: String, px: int, color: Color, face: Font, center := false) -> void:
	if center:
		at.x -= face.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x*0.5
	draw_string(face,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,px,color)

func key(x: float, y: float, w: float, value: String, text: String, active := true) -> void:
	panel(Rect2(x,y,w,28),Color("27364e"),Color("648199"),5)
	label(Vector2(x+w/2,y+19),value,14,MINT if active else GOLD,font,true)
	label(Vector2(x+w+10,y+20),text,16,IVORY,font)

func _draw() -> void:
	var cx := size.x/2
	var cy := size.y/2
	panel(Rect2(24,24,251,73),INK,Color("ac8f5b"),12)
	var gem := Vector2(59,60)
	var points := PackedVector2Array([gem+Vector2(0,-24),gem+Vector2(15,0),gem+Vector2(0,24),gem+Vector2(-15,0),gem+Vector2(0,-24)])
	draw_polyline(points,GOLD,1.8,true)
	draw_colored_polygon(PackedVector2Array([gem+Vector2(0,-16),gem+Vector2(9,0),gem+Vector2(0,16),gem+Vector2(-9,0)]),MINT)
	draw_colored_polygon(PackedVector2Array([gem+Vector2(0,-16),gem+Vector2(9,0),gem+Vector2(0,16)]),Color("2999b5"))
	label(Vector2(90,59),"SpellDraft",28,IVORY,title)
	label(Vector2(92,81),"CARRIÈRE D’AZUR",13,GOLD,font)
	panel(pause_rect(),Color("344063") if hover else INK,GOLD if hover else Color("ad9465"),10)
	for dx in [-6,3]:
		draw_rect(Rect2(pause_rect().get_center()+Vector2(dx,-9),Vector2(4,18)),GOLD)
	var y := size.y-66
	panel(Rect2(cx-339,y-14,678,56),INK,Color("887758"),13)
	key(cx-322,y,70,"ZQSD","Bouger")
	key(cx-161,y,48,"Maj","Marcher")
	key(cx-13,y,73,"Espace","Sauter")
	key(cx+147,y,30,"E","Roulade",player.cooldown<=0)
	var ratio: float = 1.0 - player.cooldown/player.RECHARGE
	draw_line(Vector2(cx+265,y+15),Vector2(cx+318,y+15),Color("344965"),5)
	draw_line(Vector2(cx+265,y+15),Vector2(cx+265+ratio*53,y+15),MINT if ratio>=1 else GOLD,5)
	if paused:
		draw_rect(Rect2(Vector2.ZERO,size),Color("050821a1"))
		panel(Rect2(cx-224,cy-147,448,294),INK,GOLD,17)
		label(Vector2(cx,cy-82),"Pause",36,IVORY,title,true)
		label(Vector2(cx,cy-38),"ZQSD, WASD ou flèches pour se déplacer",17,IVORY,font,true)
		label(Vector2(cx,cy-6),"E ou clic droit pour faire une roulade",17,IVORY,font,true)
		label(Vector2(cx,cy+26),"R pour revenir au centre",17,IVORY,font,true)
		label(Vector2(cx,cy+58),"F11 pour le plein écran",17,IVORY,font,true)
		label(Vector2(cx,cy+107),"Échap ou clic pour reprendre",18,MINT,font,true)
