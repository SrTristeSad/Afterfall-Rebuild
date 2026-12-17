extends Control
## Survival ring/compass rendering recovered from Dead Harvest. It only reads Afterfall state.
const LOW_THRESHOLD:float=25.0
const DANGER_THRESHOLD:float=10.0
const INK:=Color(0.055,0.075,0.065,0.72)
const NORMAL:=Color("e3e7df")
const LOW:=Color("d6ad70")
const CRITICAL:=Color("e47b6a")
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
	mirror_viewport.world_3d=car.get_world_3d()
	mirror_image.position=Vector2(size.x*0.5-128,12)
	mirror_image.size=Vector2(256,88)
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

static func heading_delta(target:float,current:float)->float:
	return fposmod(target-current+180.0,360.0)-180.0

func update_equipment(inv:RefCounted,gear:RefCounted)->void:
	# Restore the legacy HUD's condition indicators using Afterfall's slot state.
	var next:Array[Dictionary]=[]
	for pair in [["tool",gear.hand],["armor",gear.torso]]:
		var id:String=pair[1]
		var maximum:int=preload("res://data/item_catalog.gd").max_condition(id)
		if id.is_empty() or maximum<=0: continue
		var condition:=0
		for i in inv.capacity:
			var item:Dictionary=inv.slot(i)
			if item.get("id","")==id: condition=maxi(condition,int(item.get("condition",0)))
		var pct:=roundf(100.0*condition/maximum)
		next.append({"id":pair[0],"pct":pct,"tone":pct})
	equipment_rings=next

func update_state(needs:RefCounted,yaw:float,in_car:bool)->void:
	var next:Array[Dictionary]=[]
	for row in [["health",needs.hp],["food",needs.food],["water",needs.water],["energy",needs.energy]]:
		next.append({"id":row[0],"pct":roundf(row[1]),"tone":roundf(row[1])})
	if needs.oxygen<99.0:
		next.append({"id":"air","pct":roundf(needs.oxygen),"tone":roundf(needs.oxygen)})
	next.append_array(equipment_rings)
	var angle:=fposmod(snappedf(-rad_to_deg(yaw),0.5),360.0)
	if next!=rings or angle!=bearing or driving!=in_car:
		rings=next
		bearing=angle
		driving=in_car
		queue_redraw()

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


func _draw()->void:
	if is_instance_valid(mirror_image) and mirror_image.visible:
		draw_set_transform(Vector2(0,100))
	draw_compass()
	draw_set_transform(Vector2.ZERO)
	for i in range(rings.size()):
		var item:Dictionary=rings[i]
		if driving:
			if item.tone<=LOW_THRESHOLD:
				draw_ring(item,Vector2(30,100+i*42))
		else:
			draw_ring(item,Vector2(size.x-30-(i%4)*42,size.y-67-floori(float(i)/4)*42))
