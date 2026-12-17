extends Control
## Survival ring/compass rendering recovered from Dead Harvest. It only reads Afterfall state.
const LOW_THRESHOLD:float=25.0
const DANGER_THRESHOLD:float=10.0
const INK:=Color(0.055,0.075,0.065,0.72)
const NORMAL:=Color("e3e7df")
const LOW:=Color("d6ad70")
const CRITICAL:=Color("e47b6a")
const Wounds=preload("res://systems/survival/wounds.gd")
const Catalog=preload("res://data/item_catalog.gd")
var clock_text:String=""
var equipment_text:String="Mãos livres"
var equipment_detail:String=""
var condition_warning:String=""
var bag_full:bool=false
var building:bool=false
var touch_layout:bool=false
var compass_visible:bool=true
var active_warnings:Array[String]=[]
var bearing:float=0.0
var rings:Array[Dictionary]=[]
var driving:bool=false
var equipment_rings:Array[Dictionary]=[]
var mirror_viewport:SubViewport
var mirror_camera:Camera3D
var mirror_image:TextureRect
var mirror_elapsed:float=0.0

# Adapted from the single central mirror in Dead Harvest. Render only while
# in first-person driving; no side mirrors or extra audio/physics world.
func mirror_rect()->Rect2:
	var w:=minf(280.0,size.x*0.42)
	return Rect2(Vector2((size.x-w)*0.5,12),Vector2(w,w*0.34))

func update_rearview(car:Node3D,first_person:bool,dt:float)->void:
	var active:bool=visible and is_instance_valid(car) and first_person and DisplayServer.get_name()!="headless"
	if not active:
		if is_instance_valid(mirror_viewport):
			mirror_viewport.render_target_update_mode=SubViewport.UPDATE_DISABLED
			if mirror_image.visible:
				mirror_image.hide()
				queue_redraw()
		mirror_elapsed=0.0
		return
	if not is_instance_valid(mirror_viewport):
		mirror_viewport=SubViewport.new()
		mirror_viewport.size=Vector2i(256,88)
		mirror_viewport.render_target_update_mode=SubViewport.UPDATE_DISABLED
		add_child(mirror_viewport)
		mirror_camera=Camera3D.new()
		mirror_camera.fov=65.0
		mirror_camera.far=100.0
		mirror_viewport.add_child(mirror_camera)
		mirror_camera.current=true
		mirror_image=TextureRect.new()
		mirror_image.mouse_filter=Control.MOUSE_FILTER_IGNORE
		mirror_image.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		mirror_image.stretch_mode=TextureRect.STRETCH_SCALE
		mirror_image.flip_h=true
		add_child(mirror_image)
		mirror_image.texture=mirror_viewport.get_texture()
	if mirror_viewport.world_3d!=car.get_world_3d():
		mirror_viewport.world_3d=car.get_world_3d()
	var rect:=mirror_rect()
	mirror_image.position=rect.position
	mirror_image.size=rect.size
	if not mirror_image.visible:
		mirror_image.show()
		queue_redraw()
	mirror_elapsed+=dt
	if mirror_elapsed<1.0/15.0:
		return
	mirror_elapsed=0.0
	mirror_camera.global_transform=car.global_transform*Transform3D(Basis(Vector3.UP,PI),Vector3(0,car.dimensions.y+0.12,car.dimensions.z*0.5+0.22))
	mirror_viewport.render_target_update_mode=SubViewport.UPDATE_ONCE


func _ready()->void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)
	touch_layout=DisplayServer.is_touchscreen_available()

static func heading_delta(target:float,current:float)->float:
	return fposmod(target-current+180.0,360.0)-180.0

func update_equipment(inv:RefCounted,gear:RefCounted)->void:
	var next:Array[Dictionary]=[]
	var detail:=""
	var warnings:Array[String]=[]
	for pair in [["tool",gear.hand],["armor",gear.torso]]:
		var id:String=pair[1]
		var maximum:int=Catalog.max_condition(id)
		if id.is_empty() or maximum<=0: continue
		var condition:=0
		for i in inv.capacity:
			var item:Dictionary=inv.slot(i)
			if item.get("id","")==id and (pair[0]!="tool" or i==gear.selected): condition=maxi(condition,int(item.get("condition",0)))
		var pct:=roundf(100.0*condition/maximum)
		# The base shows protection only when worn down; a held tool always appears.
		if pair[0]=="tool" or pct<=20.0:
			next.append({"id":pair[0],"pct":pct,"tone":pct})
		if pair[0]=="tool": detail="Condição %d%%"%roundi(pct)
		if pct<=20.0: warnings.append("Ferramenta gasta" if pair[0]=="tool" else "Colete gasto")
	var full:bool=inv.slots_used()>=inv.capacity
	if full: warnings.append("Sem espaços livres")
	var held:String=gear.active_item(inv)
	var support:String=gear.support_item(inv)
	var title:String="Mãos livres" if held.is_empty() else Catalog.label(held)
	if support!="": title+=" + "+Catalog.label(support)
	var warning:=" · ".join(warnings)
	if equipment_rings!=next or equipment_text!=title or equipment_detail!=detail or condition_warning!=warning or bag_full!=full:
		equipment_rings=next
		equipment_text=title
		equipment_detail=detail
		condition_warning=warning
		bag_full=full
		queue_redraw()

func update_state(needs:RefCounted,yaw:float,in_car:bool,clock:String="",swimming:bool=false,is_building:bool=false)->void:
	var next:Array[Dictionary]=[]
	for line in [["health",needs.hp],["food",needs.food],["water",needs.water],["energy",needs.energy]]:
		var pct:=roundf(clampf(float(line[1]),0.0,100.0))
		next.append({"id":line[0],"pct":pct,"tone":pct})
	if swimming or needs.oxygen<99.0:
		next.append({"id":"air","pct":roundf(needs.oxygen),"tone":0.0 if needs.oxygen<=10.0 else roundf(needs.oxygen)})
	var wound:Dictionary=Wounds.state(needs.wound_state)
	if not wound.is_empty():
		var level:int=wound.severity
		next.append({"id":"wound","pct":roundf(float(wound.remaining)*100.0/Wounds.DURATIONS[level]),"tone":0.0 if level>=2 else 20.0})
	next.append_array(equipment_rings)
	var warnings:Array[String]=[]
	if needs.hp<=25.0: warnings.append("Vida baixa")
	if needs.food<=25.0: warnings.append("Fome crítica" if needs.food<=10.0 else "Precisa comer")
	if needs.water<=25.0: warnings.append("Sede crítica" if needs.water<=10.0 else "Precisa beber")
	if needs.energy<=25.0: warnings.append("Energia baixa")
	if needs.oxygen<=10.0: warnings.append("Oxigênio crítico · Suba à superfície")
	if not wound.is_empty(): warnings.append("%s · %d s"%[Wounds.description(needs.wound_state),ceili(wound.remaining)])
	var angle:=fposmod(snappedf(-rad_to_deg(yaw),0.5),360.0)
	if next!=rings or angle!=bearing or driving!=in_car or clock_text!=clock or warnings!=active_warnings or building!=is_building:
		rings=next
		bearing=angle
		driving=in_car
		clock_text=clock
		active_warnings=warnings
		building=is_building
		queue_redraw()

func driver_rings()->Array[Dictionary]:
	var result:Array[Dictionary]=[]
	for ring in rings:
		if ring.id in ["health","food","water","energy","air","wound"] and float(ring.tone)<=LOW_THRESHOLD:
			result.append(ring)
	return result

func caption(at: Vector2,value: String,pixels: int=12,color: Color=NORMAL,width: float=-1.0,centered: bool=false) -> void:
	var font: Font=ThemeDB.fallback_font
	var pos: Vector2=at
	if centered: pos.x-=font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels).x*0.5
	draw_string(font,pos+Vector2(1,1),value,HORIZONTAL_ALIGNMENT_LEFT,width,pixels,Color(0,0,0,0.85))
	draw_string(font,pos,value,HORIZONTAL_ALIGNMENT_LEFT,width,pixels,color)

func draw_compass() -> void:
	var center: float=size.x*0.5
	var half: float=minf(170.0,size.x*0.35)
	draw_rect(Rect2(center-half,12,half*2,38),Color(0.04,0.06,0.05,0.45))
	var cardinals: Array[String]=["N","NE","L","SE","S","SO","O","NO"]
	for degrees in range(0,360,15):
		var delta: float=heading_delta(float(degrees),bearing)
		if absf(delta)>68.0: continue
		var x: float=center+delta*half/75.0
		var major: bool=degrees%45==0
		var tint: Color=NORMAL if major else Color(0.85,0.88,0.84,0.55)
		draw_line(Vector2(x,31.0 if major else 37.0),Vector2(x,43),tint,1.0,true)
		if major: caption(Vector2(x,27),cardinals[floori(float(degrees)/45.0)],12,NORMAL,-1,true)
	draw_colored_polygon(PackedVector2Array([Vector2(center-4,45),Vector2(center+4,45),Vector2(center,51)]),LOW)
	caption(Vector2(center,65),"%03d°" % posmod(roundi(bearing),360),10,NORMAL,-1,true)

func icon_line(points: Array,color: Color) -> void:
	draw_polyline(PackedVector2Array(points),color,1.7,true)

func draw_symbol(id: String,at: Vector2,color: Color) -> void:
	draw_set_transform(at)
	match id:
		"hygiene","ill_hygiene":
			draw_rect(Rect2(-7,-1,14,7),color,false,1.7)
			for bubble in [Vector2(-4,-5),Vector2(2,-7),Vector2(6,-4)]: draw_circle(bubble,1.8,color,false,1.2)
		"health":
			icon_line([Vector2(-8,-2),Vector2(-8,-5),Vector2(-5,-7),Vector2(-2,-7),Vector2(0,-4),Vector2(2,-7),Vector2(5,-7),Vector2(8,-5),Vector2(8,-2),Vector2(0,7),Vector2(-8,-2)],color)
		"food","ill_food":
			for x in [-5.0,-2.0,1.0]: draw_line(Vector2(x,-8),Vector2(x,-2),color,1.5,true)
			icon_line([Vector2(-5,-2),Vector2(-2,1),Vector2(1,-2)],color)
			draw_line(Vector2(-2,1),Vector2(-2,8),color,1.7,true)
			icon_line([Vector2(6,-8),Vector2(3,-2),Vector2(6,0),Vector2(6,8)],color)
		"water","ill_water","wound":
			icon_line([Vector2(0,-8),Vector2(-6,1),Vector2(-6,4),Vector2(-3,7),Vector2(3,7),Vector2(6,4),Vector2(6,1),Vector2(0,-8)],color)
			if id=="wound":
				draw_line(Vector2(-3,2),Vector2(3,2),color,1.5,true)
				draw_line(Vector2(0,-1),Vector2(0,5),color,1.5,true)
		"air":
			draw_arc(Vector2(-3,0),5,-PI*0.5,PI*0.8,16,color,1.6,true)
			draw_arc(Vector2(4,0),5,PI*0.2,PI*1.5,16,color,1.6,true)
			draw_line(Vector2(0,-8),Vector2(0,2),color,1.5,true)
		"energy":
			icon_line([Vector2(2,-8),Vector2(-5,1),Vector2(0,1),Vector2(-2,8),Vector2(6,-2),Vector2(1,-2),Vector2(2,-8)],color)
		"armor":
			icon_line([Vector2(-7,-6),Vector2(-3,-8),Vector2(0,-4),Vector2(3,-8),Vector2(7,-6),Vector2(7,6),Vector2(-7,6),Vector2(-7,-6)],color)
		"tool":
			draw_line(Vector2(-6,7),Vector2(5,-5),color,2.3,true)
			icon_line([Vector2(-5,-6),Vector2(1,-8),Vector2(7,-3),Vector2(8,2)],color)
	if id.begins_with("ill_"):
		draw_circle(Vector2(8,-7),4.0,INK)
		draw_line(Vector2(8,-10),Vector2(8,-7),color,1.4,true)
		draw_circle(Vector2(8,-5),0.8,color)
	draw_set_transform(Vector2.ZERO)

func draw_ring(item: Dictionary,at: Vector2) -> void:
	var tone: float=float(item.tone)
	var color: Color=CRITICAL if tone<=DANGER_THRESHOLD else (LOW if tone<=LOW_THRESHOLD else NORMAL)
	draw_circle(at,18.0,INK)
	draw_arc(at,17.0,-PI*0.5,PI*1.5,40,Color(0.78,0.82,0.78,0.25),2.0,true)
	var pct: float=clampf(float(item.pct),0.0,100.0)
	if pct>0.0: draw_arc(at,17.0,-PI*0.5,-PI*0.5+TAU*pct/100.0,40,color,2.0,true)
	draw_symbol(str(item.id),at,color)


func ring_position(index:int)->Vector2:
	var col:int=index%4
	var row:int=floori(float(index)/4.0)
	# Touch controls reserve the lower right; keep survival rings above them.
	var y:float=size.y-24.0-row*42.0-18.0 if not touch_layout else 158.0+row*42.0
	return Vector2(size.x-20.0-(3-col)*42.0-18.0,y)

func _draw()->void:
	var has_mirror:bool=driving and is_instance_valid(mirror_image) and mirror_image.visible
	if has_mirror:
		var rect:=mirror_rect()
		draw_rect(rect.grow(5.0),Color("1b241e"))
		draw_rect(rect.grow(5.0),Color("657567"),false,2.0)
	if compass_visible:
		if has_mirror: draw_set_transform(Vector2(0,mirror_rect().end.y+6.0))
		draw_compass()
		draw_set_transform(Vector2.ZERO)
	if not clock_text.is_empty(): caption(Vector2(20,26),clock_text,14)
	var y:=48.0
	for message in active_warnings:
		caption(Vector2(20,y),message,12,LOW)
		y+=16.0
	if driving:
		var index:=0
		for ring in driver_rings():
			var at:=Vector2(30.0,maxf(94.0,y+16.0)+index*40.0)
			if at.y>size.y-(250.0 if touch_layout else 175.0): break
			draw_ring(ring,at)
			index+=1
		return
	for i in rings.size(): draw_ring(rings[i],ring_position(i))
	if not building:
		var width:=minf(350.0,maxf(100.0,size.x*0.5-230.0))
		var bottom:=size.y-43.0 if not touch_layout else size.y-258.0
		caption(Vector2(20,bottom),equipment_text,15,NORMAL,width)
		if not equipment_detail.is_empty(): caption(Vector2(20,bottom+20.0),equipment_detail,12,NORMAL,width)
		if not condition_warning.is_empty(): caption(Vector2(20,y),condition_warning,12,LOW)
