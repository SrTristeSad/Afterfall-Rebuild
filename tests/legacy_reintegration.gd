extends SceneTree
const Animal=preload("res://actors/wildlife/deer.gd")
const Policy=preload("res://systems/ecosystem/wildlife_policy.gd")
const Water=preload("res://systems/environment/water_appearance.gd")
const Ground=preload("res://systems/vehicles/vehicle_ground.gd")
const Overlay=preload("res://interfaces/survival_overlay.gd")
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
func run()->void:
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
