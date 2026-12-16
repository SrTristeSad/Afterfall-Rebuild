extends RefCounted
## Deterministic weather; seed and elapsed world time completely reconstruct it.
const Clock=preload("res://systems/environment/day_cycle.gd")
const SEASON_DAYS:=5
const SEASONS:=["Primavera","Verão","Outono","Inverno"]
const BASE_TEMPERATURE:=[23.0,30.0,19.0,12.0]
const SLOT_SECONDS := 90.0
const TRANSITION_SECONDS := 12.0
const CLEAR := 0
const CLOUDY := 1
const RAIN := 2
const FOG := 3
const NAMES := ["LIMPO", "NUBLADO", "CHUVA", "NEBLINA"]
# cloud cover, rain intensity, fog density
const STATES := [Vector3(0,0,0), Vector3(0.70,0,0.003), Vector3(0.90,1,0.007), Vector3(0.45,0,0.015)]

static func kind_for(seed_value: int, slot: int) -> int:
	if slot<=0: return CLEAR
	# Alternate a clear interval with a weather event. No mutable RNG shared with gameplay.
	if slot%2==0: return CLEAR
	var rng := RandomNumberGenerator.new()
	rng.seed=seed_value ^ (slot*1000003) ^ 290019
	return rng.randi_range(CLOUDY,FOG)

static func sample(seed_value: int, elapsed: float) -> Dictionary:
	var time := maxf(0.0,elapsed)
	var slot := floori(time/SLOT_SECONDS)
	var current := kind_for(seed_value,slot)
	var previous := kind_for(seed_value,slot-1)
	var w := smoothstep(0.0,TRANSITION_SECONDS,fmod(time,SLOT_SECONDS))
	var a: Vector3=STATES[previous]
	var b: Vector3=STATES[current]
	var value := a.lerp(b,w)
	var day:=floori((time+Clock.START_HOUR/24.0*Clock.DAY_SECONDS)/Clock.DAY_SECONDS)
	var season:=posmod(floori(float(day)/SEASON_DAYS),4)
	var hour:=Clock.hour_at(time)
	var heating:=cos((hour-15.0)*TAU/24.0)*4.0
	var temperature:=float(BASE_TEMPERATURE[season])+heating-value.x*2.0-value.y*2.5
	var wind:=clampf(0.15+value.x*0.35+value.y*0.35,0.0,1.0)
	var humidity:=clampf(0.44+value.x*0.16+value.y*0.32+value.z*9.0,0.0,1.0)
	return {"kind":current,"label":NAMES[previous if w<0.5 else current],"cloud":value.x,"rain":value.y,"fog":value.z,"day":day+1,"season":SEASONS[season],"temperature":temperature,"wind":wind,"humidity":humidity}

const SHELTER_RAIN = preload("res://systems/environment/sheltered_rain.gd")

static func make_rain(parent: Node3D) -> MultiMeshInstance3D:
	var rain := SHELTER_RAIN.new()
	rain.name="LocalRain"
	parent.add_child(rain)
	return rain
