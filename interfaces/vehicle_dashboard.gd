extends Control
## Original Dead Harvest three-dial instrument layout, adapted to local car data.
const Mechanics=preload("res://systems/vehicles/mechanics.gd")
const NORMAL:=Color("e3e7df")
const LOW:=Color("d6ad70")
const CRITICAL:=Color("e47b6a")
var view:Dictionary={}
var kmh:float=0.0
var rpm:float=0.0
var fuel:float=0.0
var gear:String="N"
var warning:String=""
func _ready()->void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)

static func car_view(car:Node3D,third_person:bool)->Dictionary:
	return {"speed":roundi(absf(car.speed)*3.6),"rpm":roundf(clampf(float(car.transmission.rpm),0.0,Mechanics.REDLINE_RPM)/10.0)*10.0,"fuel":ceilf(clampf(float(car.record.fuel),0.0,100.0)*10.0)/10.0,"gear":Mechanics.gear_label(int(car.transmission.gear)),"lights":car.lights_on,"integrity":roundi(float(car.record.components.chassis)),"component_warning":car.warning(),"mode_name":"Externa" if third_person else "Interna"}

func update_car(car:Node3D,third_person:bool=true)->void:
	var next:=car_view(car,third_person)
	if next==view: return
	view=next
	kmh=float(view.speed)
	rpm=view.rpm
	fuel=view.fuel
	gear=view.gear
	warning=view.component_warning
	queue_redraw()

func clear()->void:
	if view.is_empty(): return
	view={}
	queue_redraw()

func caption(at: Vector2,value: String,pixels: int=12,color: Color=NORMAL,width: float=-1.0,centered: bool=false) -> void:
	var font: Font=ThemeDB.fallback_font
	var pos: Vector2=at
	if centered: pos.x-=font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels).x*0.5
	draw_string(font,pos+Vector2(1,1),value,HORIZONTAL_ALIGNMENT_LEFT,width,pixels,Color(0,0,0,0.85))
	draw_string(font,pos,value,HORIZONTAL_ALIGNMENT_LEFT,width,pixels,color)

static func dial_angle(ratio: float) -> float:
	return deg_to_rad(135.0+270.0*clampf(ratio,0.0,1.0))

static func vehicle_warning(fuel: float) -> String:
	if fuel<=0.0: return "Sem combustível"
	if fuel<=10.0: return "Combustível crítico"
	if fuel<=25.0: return "Combustível baixo"
	return ""

func dial(at: Vector2,r: float,value: float,maximum: float,steps: int,tint: Color,numbered: bool) -> void:
	draw_circle(at,r+3.0,Color(0.12,0.16,0.13,0.93))
	draw_circle(at,r,Color(0.045,0.065,0.05,0.95))
	draw_arc(at,r-1.0,0.0,TAU,64,Color("657567"),1.5,true)
	for i in range(steps+1):
		var ratio: float=float(i)/float(steps)
		var angle: float=dial_angle(ratio)
		var direction:=Vector2(cos(angle),sin(angle))
		var major: bool=i%2==0
		draw_line(at+direction*(r-5),at+direction*(r-(12 if major else 8)),NORMAL,1.4,true)
		if numbered and major:
			caption(at+direction*(r-22)+Vector2(0,3),str(roundi(maximum*ratio)),10,NORMAL,-1,true)
	var needle_angle: float=dial_angle(value/maxf(maximum,0.001))
	draw_line(at,at+Vector2(cos(needle_angle),sin(needle_angle))*(r-12),tint,2.5,true)
	draw_circle(at,3.0,NORMAL)

func draw_vehicle(vehicle: Dictionary) -> void:
	var r: float=clampf(minf(size.x*0.10,size.y*0.15),28.0,74.0)
	var center:=Vector2(size.x*0.5,size.y-r-36.0)
	var small: float=r*0.73
	var fuel_at:=center+Vector2(-r-small-12,8)
	var rpm_at:=center+Vector2(r+small+12,8)
	var speed: int=maxi(0,int(vehicle.get("speed",0)))
	var fuel: float=clampf(float(vehicle.get("fuel",0.0)),0.0,100.0)
	var rpm: float=clampf(float(vehicle.get("rpm",0.0)),0.0,Mechanics.REDLINE_RPM)
	var fuel_color: Color=CRITICAL if fuel<=10.0 else (LOW if fuel<=25.0 else NORMAL)
	var rpm_color: Color=CRITICAL if rpm>=Mechanics.REDLINE_RPM*0.90 else Color("e38b66")
	dial(center,r,float(speed),60.0,12,Color("e38b66"),r>=46.0)
	caption(center+Vector2(0,-r*0.24),str(vehicle.get("gear","N")),roundi(r*0.24),LOW,-1,true)
	caption(center+Vector2(0,r*0.49),"%03d" % speed,roundi(r*0.35),NORMAL,-1,true)
	caption(center+Vector2(0,r*0.74),"km/h",11,NORMAL,-1,true)
	dial(fuel_at,small,fuel,100.0,8,fuel_color,false)
	caption(fuel_at+Vector2(0,small*0.48),"%d%%" % ceili(fuel),12,fuel_color,-1,true)
	caption(Vector2(fuel_at.x,size.y-28),"COMBUSTÍVEL",10,NORMAL,-1,true)
	dial(rpm_at,small,rpm/1000.0,Mechanics.REDLINE_RPM/1000.0,12,rpm_color,small>=42.0)
	draw_arc(rpm_at,small-3.0,dial_angle(0.90),dial_angle(1.0),12,CRITICAL,2.0,true)
	caption(rpm_at+Vector2(0,small*0.48),"%.1f" % (rpm/1000.0),12,rpm_color,-1,true)
	caption(Vector2(rpm_at.x,size.y-28),"RPM ×1000",10,NORMAL,-1,true)
	var warning: String=vehicle_warning(fuel)
	var status: String="Faróis ligados" if bool(vehicle.get("lights",false)) else "Faróis desligados"
	status="Carro %d%%  •  " % vehicle.get("integrity",100)+status
	if not warning.is_empty(): status+="  •  "+warning
	caption(center+Vector2(0,-r-12),status,12,fuel_color if not warning.is_empty() else NORMAL,-1,true)
	var mechanical: String=str(vehicle.get("component_warning",""))
	if not mechanical.is_empty() and mechanical not in ["SEM COMBUSTÍVEL","RESERVA DE COMBUSTÍVEL"]: caption(center+Vector2(0,-r-29),mechanical,12,NORMAL if mechanical=="MOTOR DESLIGADO" else CRITICAL if rpm<=0.0 or mechanical.begins_with("Vazamento") else LOW,-1,true)
	var trunk_hint: String="  |  Tab: porta-malas · B: módulo" if speed==0 else ""
	caption(Vector2(center.x,size.y-9),"V: "+str(vehicle.get("mode_name","Câmera"))+trunk_hint+"  |  Clique dir.: sair",10,NORMAL,-1,true)

func _draw()->void:
	if view.is_empty(): return
	draw_vehicle(view)
	caption(Vector2(size.x*0.5,size.y-minf(74.0,size.y*0.15)*2.0-78.0),"H: motor  ·  R: faróis  ·  Espaço: freio",11,NORMAL,-1,true)
