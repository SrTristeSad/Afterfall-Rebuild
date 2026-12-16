extends RefCounted
## Adapted from Dead Harvest vehicle_survival.gd: transmission and wear.
const TANK := 100.0
const CAN_VALUE := 25.0
const BURN_RATE := 0.12
# Simplified automatic transmission. The existing 13 m/s arcade physics
# stays authoritative; gear hysteresis and wheel speed drive engine RPM.
const IDLE_RPM: float=850.0
const REDLINE_RPM: float=6000.0
const SHIFT_UP := [3.6,7.1,10.4]
const SHIFT_DOWN := [2.7,6.0,9.2]
const GEAR_SPEED := [4.2,7.8,11.2,15.0]

static func transmission_reset() -> Dictionary:
	return {"gear":0,"rpm":0.0}

static func gear_label(gear: int) -> String:
	if gear<0: return "R"
	if gear==0: return "N"
	return str(clampi(gear,1,4))

static func transmission_step(previous: Dictionary,signed_speed: float,throttle: float,running: bool,dt: float) -> Dictionary:
	if not running: return transmission_reset()
	var speed: float=absf(signed_speed) if is_finite(signed_speed) else 0.0
	var input: float=clampf(throttle,-1.0,1.0) if is_finite(throttle) else 0.0
	var gear: int=clampi(int(previous.get("gear",0)),-1,4)
	# Direction follows actual motion until nearly stopped: pressing reverse
	# while rolling forwards must not announce reverse prematurely.
	if speed>0.25 and signed_speed<0.0:
		gear=-1
	elif speed<=0.25 and input< -0.05:
		gear=-1
	elif speed<=0.25 and absf(input)<=0.05:
		gear=0
	else:
		gear=clampi(gear,1,4)
		while gear<4 and speed>=float(SHIFT_UP[gear-1]):
			gear+=1
		while gear>1 and speed<float(SHIFT_DOWN[gear-2]):
			gear-=1
	var target: float=IDLE_RPM
	if gear!=0:
		var reference: float=13.0 if gear==-1 else float(GEAR_SPEED[gear-1])
		var load: float=absf(input) if float(gear)*input>0.0 else 0.0
		target=clampf(IDLE_RPM+speed/reference*4200.0+load*550.0,IDLE_RPM,REDLINE_RPM)
	var rpm: float=float(previous.get("rpm",0.0))
	if not is_finite(rpm) or rpm<IDLE_RPM: rpm=IDLE_RPM
	rpm=move_toward(clampf(rpm,IDLE_RPM,REDLINE_RPM),target,maxf(dt,0.0)*6500.0)
	return {"gear":gear,"rpm":rpm}


# Independent persistent component condition, not fuel quantity or salvage progress.
const COMPONENT_KEYS := ["engine","battery","tank","tire_fl","tire_fr","tire_rl","tire_rr","chassis","radiator","suspension","wheels","doors","lights","windshield"]
const COMPONENT_NAMES := ["Motor","Bateria","Tanque","Pneu DE","Pneu DD","Pneu TE","Pneu TD","Chassi","Radiador","Suspensão","Rodas","Portas","Faróis","Para-brisa"]

static func components_default() -> Dictionary:
	var result: Dictionary={}
	for key in COMPONENT_KEYS: result[key]=100.0
	return result

static func valid_components(value: Variant) -> bool:
	if not value is Dictionary: return false
	for key in value:
		if key not in COMPONENT_KEYS: return false
		var condition: Variant=value[key]
		if not (condition is int or condition is float) or not is_finite(float(condition)): return false
		if float(condition)<0.0 or float(condition)>100.0: return false
	return true

static func clean_components(value: Variant) -> Dictionary:
	var result: Dictionary=components_default()
	if not value is Dictionary: return result
	for key in COMPONENT_KEYS:
		var condition: Variant=value.get(key,100.0)
		if (condition is int or condition is float) and is_finite(float(condition)):
			result[key]=clampf(float(condition),0.0,100.0)
	return result

static func degrade(state: Dictionary,key: String,amount: float) -> void:
	state[key]=maxf(0.0,float(state[key])-maxf(0.0,amount))

static func component_start(previous: Dictionary) -> Dictionary:
	var state: Dictionary=clean_components(previous)
	degrade(state,"battery",0.15)
	return state

# Distance is measured by actual displacement; collisions are supplied once
# per new contact, not every physics tick. All results remain in [0,100].
# Mechanical penalties are evaluated separately from condition changes.
static func component_step(previous: Dictionary,meters: float,throttle: float,running: bool,dt: float,impact: float=0.0,normal: Vector3=Vector3.ZERO) -> Dictionary:
	var state: Dictionary=clean_components(previous)
	var travel: float=absf(meters) if is_finite(meters) else 0.0
	var elapsed: float=maxf(0.0,dt) if is_finite(dt) else 0.0
	var load: float=clampf(absf(throttle),0.0,1.0) if is_finite(throttle) else 0.0
	if running: degrade(state,"engine",elapsed*(0.002+load*0.010)*(1.0+maxf(0.0,35.0-float(state.radiator))*0.065))
	degrade(state,"suspension",travel*0.0008)
	degrade(state,"wheels",travel*0.0005)
	for key in ["tire_fl","tire_fr","tire_rl","tire_rr"]:
		degrade(state,key,travel*0.003)
	if not is_finite(impact) or impact<3.0 or not normal.is_finite(): return state
	var damage: float=minf(18.0,(impact-3.0)*1.5)
	degrade(state,"chassis",damage*0.65)
	degrade(state,"suspension",damage*0.25)
	degrade(state,"wheels",damage*0.20)
	if absf(normal.x)>absf(normal.z):
		var side: String="l" if normal.x>0.0 else "r"
		degrade(state,"doors",damage*0.6)
		degrade(state,"tire_f"+side,damage)
		degrade(state,"tire_r"+side,damage*0.6)
	elif normal.z>0.0:
		degrade(state,"engine",damage)
		degrade(state,"radiator",damage*0.8)
		degrade(state,"lights",damage*0.5)
		degrade(state,"windshield",damage*0.4)
		degrade(state,"battery",damage*0.35)
		degrade(state,"tire_fl",damage*0.25)
		degrade(state,"tire_fr",damage*0.25)
	elif normal.z<0.0:
		degrade(state,"tank",damage)
		degrade(state,"tire_rl",damage*0.25)
		degrade(state,"tire_rr",damage*0.25)
	return state

