extends SceneTree
const Animal=preload("res://actors/wildlife/deer.gd")
const Policy=preload("res://systems/ecosystem/wildlife_policy.gd")
const Water=preload("res://systems/environment/water_appearance.gd")
const Ground=preload("res://systems/vehicles/vehicle_ground.gd")
const Overlay=preload("res://interfaces/survival_overlay.gd")
const HUD=preload("res://interfaces/hud.gd")
const Inventory=preload("res://systems/inventory/inventory.gd")
const Gear=preload("res://systems/inventory/equipment.gd")
const Vehicle=preload("res://actors/vehicles/vehicle.gd")
const Data=preload("res://systems/vehicles/vehicle_data.gd")
const Dashboard=preload("res://interfaces/vehicle_dashboard.gd")
const Wounds=preload("res://systems/survival/wounds.gd")
const Needs=preload("res://systems/survival/needs.gd")
var checks:=0
var failures:=0
func _initialize()->void:
	call_deferred("run")
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL: "+label)
class Slope:
	func surface_height_at(x:float,z:float)->float:
		return z*0.2+x*0.1
func test_hud()->void:
	var hud:=HUD.new()
	root.add_child(hud)
	await process_frame
	var bag:=Inventory.new()
	var gear:=Gear.new()
	bag.change({"axe":1,"vest":1,"apple":2})
	gear.equip(bag,"axe")
	gear.equip(bag,"vest")
	gear.bind(bag,"axe",0)
	gear.bind(bag,"apple",1)
	gear.activate(bag,0)
	var durable:int=bag.best_usable_slot("vest")
	bag.wear(durable,85)
	var before:=bag.slots_snapshot()
	var equipment_before:=gear.snapshot()
	hud.render_quick(bag,gear)
	var needs:=Needs.new()
	needs.food=8.0
	needs.oxygen=9.0
	Wounds.add_contact(needs.wound_state,16)
	hud.render(needs,120.0,PI/2,"Clique · abrir","Oficina",{},false,false,true,0.5)
	check(hud.survival_overlay.visible and hud.quickbar.visible and hud.reticle.visible and not hud.dashboard.visible,"survival screen and no driving HUD")
	check(hud.reticle.last_visual==["dot"],"legacy contextual dot")
	check(hud.survival_overlay.rings.size()==8 and hud.survival_overlay.equipment_detail=="Condição 100%","actual equipment, fatigue, air and bleeding rings")
	check("Fome crítica" in hud.survival_overlay.active_warnings and "Oxigênio crítico · Suba à superfície" in hud.survival_overlay.active_warnings,"critical needs contextual warnings")
	check(hud.survival_overlay.rings.any(func(r:Dictionary)->bool:return r.id=="wound" and r.tone==0.0),"bleeding ring severity")
	check(hud.quick_icons[0].texture!=null and hud.quick_values[1].text=="2" and not hud.quick_buttons[2].visible,"compact hotbar mirrors real bindings")
	check(hud.quick_buttons[0].get_theme_stylebox("normal")==hud.compact_selected,"equipped slot outlined")
	check(bag.slots_snapshot()==before and gear.snapshot()==equipment_before,"HUD never mutates inventory or equipment")
	hud.render(needs,120.0,0.0,"","",{},false,false,false,0.5)
	check(hud.reticle.last_visual[0]=="aim","original free reticle")
	hud.survival_overlay.size=Vector2(1280,720)
	check(hud.survival_overlay.mirror_rect().size.x==280.0,"original centered responsive mirror bounds")
	check(hud.survival_overlay.ring_position(0).distance_to(hud.survival_overlay.ring_position(1))==42.0,"survival rings evenly spaced")
	hud.survival_overlay.touch_layout=true
	check(hud.survival_overlay.ring_position(0).y<300.0,"touch rings clear lower controls")
	hud.survival_overlay.touch_layout=false
	var car:=Vehicle.new()
	root.add_child(car)
	var row:=Data.create("sedan_0",Vector3.ZERO)
	for key in row.components: row.components[key]=100.0
	row.components.chassis=87.0
	row.fuel=8.0
	car.setup("sedan_0",row)
	car.speed=-4.0
	car.transmission={"gear":-1,"rpm":3100.0}
	car.running=true
	car.lights_on=true
	hud.render_vehicle(car,false)
	hud.render(needs,120.0,0.0,"H motor")
	check(hud.dashboard.visible and not hud.quickbar.visible and not hud.reticle.visible and not hud.prompt.visible,"driving hides walking controls")
	check(hud.dashboard.view.speed==14 and hud.dashboard.view.gear=="R" and hud.dashboard.view.rpm==3100.0,"speed, reverse and rpm use actual values")
	check(hud.dashboard.view.fuel==8.0 and hud.dashboard.view.integrity==87 and hud.dashboard.view.lights and hud.dashboard.view.mode_name=="Interna","vehicle status and internal camera")
	check(Dashboard.vehicle_warning(8.0)=="Combustível crítico" and Dashboard.vehicle_warning(0.0)=="Sem combustível","legacy fuel warnings")
	check(hud.survival_overlay.driver_rings().size()==3 and not hud.survival_overlay.driver_rings().any(func(r:Dictionary)->bool:return r.id in ["armor","tool"]),"driver shows only critical survival rings")
	hud.render_vehicle(car,true)
	check(hud.dashboard.view.mode_name=="Externa","camera indicator switches")
	car.record.components.engine=0.0
	hud.render_vehicle(car,true)
	check(hud.dashboard.view.component_warning=="MOTOR DANIFICADO","broken engine warning")
	hud.open_inventory(bag,gear)
	hud.render(needs,120.0,0.0,"")
	check(not hud.dashboard.visible and not hud.survival_overlay.visible and hud.inventory_view!=null,"inventory hides the whole HUD")
	hud.close()
	hud.render_vehicle(null)
	hud.render(needs,120.0,0.0,"")
	check(hud.dashboard.view.is_empty() and not hud.dashboard.visible and hud.quickbar.visible,"after exit restores walking HUD")
	hud.queue_free()
	car.queue_free()
	await process_frame

func run()->void:
	await test_hud()
	for i in Animal.ANIMALS.size():
		var actor:=Animal.new()
		actor.animal_index=i
		root.add_child(actor)
		check(is_instance_valid(actor.animation),"loaded actual model "+actor.animal_name())
		if actor.animation:
			for clip in ["Idle","Walk","Gallop","Eating","Death"]:
				check(actor.animation.has_animation(clip),"animation "+actor.animal_name()+" "+clip)
		root.remove_child(actor)
		actor.free()
	check(Policy.decide("wolf",false,true,false)==Policy.Intent.ATTACK,"wolf hunts")
	check(Policy.decide("bull",false,true,false)==Policy.Intent.ATTACK,"bull defends")
	check(Policy.decide("fox",false,true,false)==Policy.Intent.FLEE,"fox flees")
	var wet:=Water.sample(50,10,{"rain":0.8,"cloud":0.9},0.3,Color.WHITE,2)
	check(wet.rain_strength==0.8 and wet.detail_level==2 and wet.wind_strength>0.5,"water receives weather")
	var contact:=Ground.contact(Slope.new(),Vector3.ZERO,0.0,0.8,1.8)
	check(contact.near and absf(contact.grade-0.2)<0.001 and absf(contact.pitch)>0.1 and absf(contact.roll)>0.05,"four-wheel contact tilt")
	var hud:=Overlay.new()
	root.add_child(hud)
	var needs:=Needs.new()
	needs.oxygen=40
	hud.update_state(needs,PI/2,false)
	check(hud.rings.size()==5 and is_equal_approx(hud.bearing,270.0),"survival rings and heading")
	hud.free()
	print("Legacy reintegration: %d checks, %d failures."%[checks,failures])
	quit(1 if failures else 0)
