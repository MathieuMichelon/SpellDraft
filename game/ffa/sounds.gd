extends Node

# Petite banque de sons synthétisés une fois au démarrage, sans fichier externe.
const BANK := {
	"cast":[870,360,0.28,0.18],"slash":[570,65,0.22,0.78],"charge":[260,1110,0.47,0.1],
	"bass":[175,48,0.29,0.13],"arrow":[1420,460,0.17,0.35],"ray":[1580,126,0.25,0.16],
	"hit":[215,55,0.13,0.58],"crit":[1110,72,0.26,0.39],"shock":[119,34,0.49,0.58],
	"xp":[660,990,0.19,0.0],"fall":[590,96,0.65,0.12],"ultimate":[110,330,1.04,0.1],
	"choice":[440,880,0.32,0.0],"ready":[392,784,0.58,0.0],"victory":[330,990,1.32,0.0],
	"roll":[310,90,0.22,0.84],"jump":[235,560,0.19,0.22]
}
var muted := false
var streams := {}
var pool := []
var played := {}
var random := RandomNumberGenerator.new()

func _ready() -> void:
	random.seed = 123
	for i in 12:
		var player := AudioStreamPlayer.new()
		add_child(player)
		pool.append(player)
	for id in BANK: streams[id] = synth(id,BANK[id])

func synth(id,settings) -> AudioStreamWAV:
	var sound = AudioStreamWAV.new()
	var rate = 22050
	sound.mix_rate = rate
	sound.format = AudioStreamWAV.FORMAT_16_BITS
	var buffer = PackedByteArray()
	var samples = int(rate*settings[2])
	buffer.resize(samples*2)
	var phase = 0.0
	var noise = 0.0
	for i in samples:
		var t = float(i)/samples
		var pitch = lerpf(settings[0],settings[1],1-pow(1-t,3))
		if id in ["xp","choice","ready","victory","ultimate"]:
			pitch = settings[0]*[1.0,1.25,1.5,2.0][mini(3,int(t*5))]
		phase += TAU*pitch/rate
		noise = 0.6*noise+0.4*random.randf_range(-1,1)
		var chord = 0.66*sin(phase)+0.21*sin(phase*2.01)+0.13*sin(phase*3)
		if id in ["ultimate","victory","ready"]: chord = 0.58*chord+0.2*sin(phase*0.501)+0.22*sin(phase*1.499)
		var env = minf(1.0,t*44)*pow(1-t,1.8)
		var amp = lerpf(chord,noise*1.8,settings[3])*env
		buffer.encode_s16(i*2,clampi(int(amp*28500),-32767,32767))
	sound.data = buffer
	return sound

func play_cue(id: String, attenuation := 0.0) -> void:
	if muted: return
	var now = Time.get_ticks_msec()
	if now-played.get(id,-500)<75: return
	played[id] = now
	for voice in pool:
		if voice.playing: continue
		voice.stream = streams[id]
		voice.pitch_scale = random.randf_range(0.94,1.04)
		voice.volume_db = -12.0+attenuation
		voice.play()
		return

func toggle() -> void:
	muted = not muted
	if muted:
		for voice in pool: voice.stop()
	else: play_cue("choice")
