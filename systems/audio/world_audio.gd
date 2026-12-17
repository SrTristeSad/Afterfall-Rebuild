extends Node
## Audio local: a fixed pool of players; no resource generation during gameplay.
const Clock=preload("res://systems/environment/day_cycle.gd")
const SOUNDS:Dictionary={
	"wind":preload("res://assets/sounds/ambient_wind.ogg"),
	"rain":preload("res://assets/sounds/ambient_rain.ogg"),
	"night":preload("res://assets/sounds/ambient_night.ogg"),
	"dirt":preload("res://assets/sounds/step_dirt.ogg"),
	"water":preload("res://assets/sounds/step_water.ogg"),
	"alert":preload("res://assets/sounds/zombie_alert.ogg"),
	"attack":preload("res://assets/sounds/zombie_attack.ogg"),
	"hurt":preload("res://assets/sounds/zombie_hurt.ogg"),
	"death":preload("res://assets/sounds/zombie_death.ogg"),
	"swing":preload("res://assets/sounds/swing.ogg"),
	"impact":preload("res://assets/sounds/impact.ogg")
}
static var prefs_path:="user://audio.cfg"
var levels:Dictionary={"ambience":0.65,"effects":0.7}
var loops:Dictionary={}
var foot:AudioStreamPlayer
var action:AudioStreamPlayer
var enemy:AudioStreamPlayer3D
var engine:AudioStreamPlayer
var rolling:AudioStreamPlayer
var ignition:AudioStreamPlayer
var last_position:=Vector3(INF,INF,INF)
var walked:float=0.0
var paused:bool=false
var mix:Dictionary={"wind":0.0,"rain":0.0,"night":0.0}

func _ready()->void:
	var prefs:=ConfigFile.new()
	if prefs.load(prefs_path)==OK:
		for key in levels:
			var value:Variant=prefs.get_value("audio",key,levels[key])
			if (value is float or value is int) and is_finite(float(value)):
				levels[key]=clampf(float(value),0.0,1.0)
	for key in mix:
		var track:AudioStreamOggVorbis=SOUNDS[key].duplicate() as AudioStreamOggVorbis
		track.loop=true
		var voice:=AudioStreamPlayer.new()
		add_child(voice)
		voice.stream=track
		voice.volume_db=-80
		voice.play()
		loops[key]=voice
	foot=AudioStreamPlayer.new()
	add_child(foot)
	action=AudioStreamPlayer.new()
	add_child(action)
	enemy=AudioStreamPlayer3D.new()
	enemy.max_distance=22.0
	enemy.unit_size=4.0
	add_child(enemy)

	for file in ["engine","roll","start"]:
		var voice:=AudioStreamPlayer.new()
		add_child(voice)
		var track:=load("res://assets/sounds/vehicle_"+file+".ogg") as AudioStreamOggVorbis
		track=track.duplicate()
		track.loop=file!="start"
		voice.stream=track
		voice.volume_db=-80.0
		match file:
			"engine": engine=voice
			"roll": rolling=voice
			"start": ignition=voice

func vehicle_start()->void:
	if levels.effects>0:
		ignition.volume_db=gain(0.44*levels.effects)
		ignition.play()

func vehicle_mix(car:Node3D)->void:
	var seated:=is_instance_valid(car) and not paused
	var motor:bool=seated and car.running and levels.effects>0
	var moving:bool=seated and absf(car.speed)>0.4 and levels.effects>0
	if motor:
		engine.pitch_scale=clampf(0.7+float(car.transmission.rpm)/3700.0,0.7,2.2)
		engine.volume_db=gain(0.32*levels.effects)
		if not engine.playing: engine.play()
	else:
		engine.stop()
	if moving:
		rolling.pitch_scale=clampf(0.65+absf(car.speed)/9.0,0.65,1.8)
		rolling.volume_db=gain(0.25*levels.effects*clampf(absf(car.speed)/5.0,0.1,1.0))
		if not rolling.playing: rolling.play()
	else:
		rolling.stop()
	if not seated or levels.effects<=0:
		ignition.stop()

func set_level(key:String,value:float)->void:
	if not levels.has(key) or not is_finite(value):
		return
	levels[key]=clampf(value,0.0,1.0)
	var prefs:=ConfigFile.new()
	for id in levels:
		prefs.set_value("audio",id,levels[id])
	prefs.save(prefs_path)
	if levels.effects<=0.0:
		for voice in [foot,action,enemy,engine,rolling,ignition]:
			voice.stop()

func gain(value:float)->float:
	return linear_to_db(maxf(0.0001,value))

func step(dt:float,p:CharacterBody3D,weather:Dictionary,elapsed:float,covered:bool)->void:
	var rain:float=weather.get("rain",0.0)
	var night:=1.0-smoothstep(0.05,0.4,float(Clock.sample(elapsed).sun_energy))
	var exposure:=0.27 if covered else 1.0
	var goals:Dictionary={"wind":0.20*float(weather.get("wind",0.2))*exposure,"rain":rain*(0.17 if covered else 0.42),"night":night*0.13*(1.0-rain)*exposure}
	for key in mix:
		var target:float=goals[key]*levels.ambience*(0.20 if paused else 1.0)
		mix[key]=move_toward(float(mix[key]),target,dt*0.4)
		loops[key].volume_db=gain(mix[key])
		loops[key].pitch_scale=0.86 if key=="rain" and covered else 1.0
	if paused or not p.active or p.driving:
		last_position=Vector3(INF,INF,INF)
		walked=0.0
		return
	var distance:=Vector2(p.position.x-last_position.x,p.position.z-last_position.z).length()
	last_position=p.position
	if not is_finite(distance) or distance>2.0:
		walked=0.0
		return
	if p.is_on_floor() or p.swimming:
		walked+=distance
		var stride:=0.95 if p.is_exerting else (0.65 if p.crouching else 0.80)
		if walked>=stride:
			walked=fmod(walked,stride)
			var wet:bool=p.swimming or (p.terrain!=null and p.terrain.water_depth(p.position.x,p.position.z)>0.10 and p.position.y<0.1)
			play_voice(foot,"water" if wet else "dirt",0.27 if p.crouching else 0.54)

func play_voice(voice:Node,key:String,volume:float)->void:
	if paused or levels.effects<=0.0 or not SOUNDS.has(key):
		return
	voice.stream=SOUNDS[key]
	voice.volume_db=gain(volume*levels.effects)
	voice.play()

func effect(key:String)->void:
	play_voice(action,key,0.60)

func threat_effect(key:String,at:Vector3)->void:
	enemy.global_position=at
	play_voice(enemy,key,0.68)

func shutdown()->void:
	# Explicitly retire playback and its resource references before changing
	# worlds (particularly rapid menu/reload and Android suspension).
	for voice in get_children():
		if voice is AudioStreamPlayer or voice is AudioStreamPlayer3D:
			voice.stop()
			voice.stream=null

func _exit_tree()->void:
	shutdown()
