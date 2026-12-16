extends Control
## Instrument cluster: speed, RPM, fuel, gear and mechanical warning only.
var kmh:float=0.0
var rpm:float=0.0
var fuel:float=0.0
var gear:String="N"
var warning:String=""
const Mechanics=preload("res://systems/vehicles/mechanics.gd")
const IVORY=Color("#ece3cf")
const AMBER=Color("#edb56f")
func update_car(car:Node3D)->void:
	kmh=absf(car.speed)*3.6
	rpm=float(car.transmission.rpm)
	fuel=float(car.record.fuel)
	gear=Mechanics.gear_label(int(car.transmission.gear))
	warning=car.warning()
	queue_redraw()
func text_at(at:Vector2,value:String,font_size:int=16,color:Color=IVORY)->void:
	var font:=ThemeDB.fallback_font
	var w:=font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x
	draw_string(font,at-Vector2(w/2,0),value,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,color)
func dial(center:Vector2,r:float,value:float,max_value:float,divisions:int,label:String,number:String)->void:
	draw_circle(center,r+6,Color("#0d1515"))
	draw_arc(center,r,-PI*1.25,PI*0.25,64,Color("#6f766e"),2,true)
	for i in range(divisions+1):
		var theta:float=lerpf(-PI*1.25,PI*0.25,float(i)/divisions)
		var axis:=Vector2(cos(theta),sin(theta))
		draw_line(center+axis*(r-9),center+axis*r,IVORY,2,true)
	var angle:float=lerpf(-PI*1.25,PI*0.25,clampf(value/max_value,0,1))
	draw_line(center,center+Vector2(cos(angle),sin(angle))*(r-12),AMBER,3,true)
	draw_circle(center,4,AMBER)
	text_at(center+Vector2(0,21),number,19)
	text_at(center+Vector2(0,39),label,12)
func _draw()->void:
	draw_style_box(panel_style(),Rect2(Vector2.ZERO,size))
	dial(Vector2(67,65),48,kmh,60,6,"km/h","%02d"%roundi(kmh))
	dial(Vector2(287,65),48,rpm,6000,6,"RPM ×1000","%.1f"%(rpm/1000.0))
	text_at(Vector2(177,36),"MARCHA",12)
	text_at(Vector2(177,67),gear,28)
	text_at(Vector2(177,87),"COMBUSTÍVEL",11)
	draw_rect(Rect2(131,94,92,9),Color("#48504a"))
	draw_rect(Rect2(131,94,92*clampf(fuel/100.0,0,1),9),AMBER if fuel<15 else Color("#9eac85"))
	text_at(Vector2(177,119),"%d%%"%roundi(fuel),13)
	text_at(Vector2(177,143),warning,13,AMBER)
func panel_style()->StyleBoxFlat:
	var style:=StyleBoxFlat.new()
	style.bg_color=Color(0.05,0.08,0.07,0.88)
	style.border_color=Color("#70786b")
	style.set_border_width_all(1)
	style.set_corner_radius_all(10)
	return style
