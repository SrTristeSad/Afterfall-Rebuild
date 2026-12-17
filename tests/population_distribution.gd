extends SceneTree
const Layout=preload("res://systems/world/world_layout.gd")
const Profile=preload("res://systems/world/world_terrain.gd")
const Sites=preload("res://systems/world/exploration_sites.gd")
const Population=preload("res://systems/world/population_plan.gd")
const Stream=preload("res://systems/world/world_stream.gd")
const Fleet=preload("res://systems/vehicles/vehicle_fleet.gd")
const Data=preload("res://systems/vehicles/vehicle_data.gd")
const Save=preload("res://core/persistence/save_store.gd")
const Salvage=preload("res://systems/recycling/prop_salvage.gd")
const Inventory=preload("res://systems/inventory/inventory.gd")
var checks:=0
var failures:=0

func check(ok:bool,what:String)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(what)

func _initialize()->void:
	call_deferred("run")

func audit(seed_value:int)->Vector2i:
	var ground:=Profile.new()
	ground.configure(seed_value)
	var totals:Dictionary={"salvage":0,"cars":0,"infected":0}
	var conditions:Dictionary={}
	var profiles:Dictionary={}
	var populated:=0
	var quiet:=0
	var sample:=Vector2i.ZERO
	for z in range(-Layout.RADIUS,Layout.RADIUS+1):
		for x in range(-Layout.RADIUS,Layout.RADIUS+1):
			var coord:=Vector2i(x,z)
			var terrain:RefCounted=ground.build(coord)
			var local_seed:=Layout.region_seed(seed_value,coord)
			var desc:=Layout.site(seed_value,coord)
			var site:=Sites.choose(local_seed,coord,terrain)
			var plan:=Population.make(local_seed,coord,terrain,desc,site)
			check(plan==Population.make(local_seed,coord,terrain,desc,site),"repeatable plan")
			if coord==Vector2i.ZERO:
				check(plan.reserved.is_empty(),"origin unchanged")
				continue
			for type in totals:
				totals[type]+=plan[type].size()
			var inhabited:bool=desc.kind!="forest" or not site.is_empty()
			if inhabited:
				if plan.salvage.size()>=3 and plan.infected.size()>=2 and plan.cars.size()>=1: populated+=1
			else:
				quiet+=1
				check(plan.infected.size()<=1 and plan.salvage.size()<=2 and plan.cars.size()<=1,"quiet forest has lower density")
			for i in plan.reserved.size():
				var row:Dictionary=plan.reserved[i]
				check(Population.clear_point(row.at,row.radius,desc,site,plan.reserved.slice(0,i)),"placement clears roads, sites and other objects")
				check(Population.dry_flat(terrain,row.at,row.radius,1.15),"dry stable terrain")
			for row in plan.salvage:
				check(Salvage.steps(row.id)==2,"contextual prop uses existing dismantling steps")
				profiles[row.profile]=true
			for row in plan.cars:
				var id:=Data.field_id(coord,row.slot)
				var car:=Data.create_field(id,Vector3.ZERO,row)
				check(Data.field_valid(id),"valid stable vehicle id")
				conditions[row.condition]=int(conditions.get(row.condition,0))+1
				match row.condition:
					"ready": check(Data.can_start(car),"ready car starts")
					"dry": check(Data.start_issues(car)==["Sem combustível"],"dry car needs fuel only")
					"damaged": check(not Data.can_start(car) and car.components.chassis>0,"damaged repairable car")
					"wreck": check(car.components.chassis==0 and not car.scrapped,"cold wreck recoverable")
				if sample==Vector2i.ZERO and not plan.salvage.is_empty() and not plan.infected.is_empty(): sample=coord
	check(totals.salvage>=180 and totals.cars>=40 and totals.infected>=120,"meaningful global expansion")
	check(conditions.size()==4 and profiles.size()==9,"all conditions and object profiles")
	check(populated>=30 and quiet>=5,"inhabited sites and quiet areas both present")
	print("Seed %d: additional %s; vehicle conditions %s; populated %d, quiet %d."%[seed_value,totals,conditions,populated,quiet])
	return sample

func run()->void:
	var sample:=audit(638412)
	audit(14791)
	var stream:=Stream.new()
	root.add_child(stream)
	stream.setup(638412,{},Vector3.ZERO)
	var fleet:=Fleet.new()
	root.add_child(fleet)
	fleet.setup(stream,{})
	var initial:Dictionary=fleet.records.duplicate(true)
	var origin:=Layout.origin(sample)
	stream.set_focus(Vector3(origin.x,0,origin.y))
	fleet.reconcile()
	var region:Node3D=stream.regions[sample]
	check(not region.population.salvage.is_empty() and not region.population.infected.is_empty() and not region.population.cars.is_empty(),"actual loaded contextual objects")
	var prop_id:String=region.population.salvage[0].id
	var zombie_id:String=region.population.infected[0].id
	var car_id:=Data.field_id(sample,region.population.cars[0].slot)
	check(region.targets.has(prop_id) and region.threats.has(zombie_id) and fleet.cars.has(car_id),"actual actors exist")
	for id in initial:
		check(fleet.records[id]==initial[id],"legacy vehicle record unchanged")
	var bag:=Inventory.new()
	check(not region.strip_prop(prop_id,bag).is_empty(),"first dismantling stage")
	var zombie:Node3D=region.threats[zombie_id]
	zombie.take_hit(8)
	var state:Dictionary=region.state_snapshot()
	check(Save.valid_region_state(state) and region.targets[prop_id].progress==1,"partial prop and zombie injury valid save")
	stream.unload_region(sample)
	stream.load_region(sample)
	region=stream.regions[sample]
	check(region.targets[prop_id].progress==1 and region.threats[zombie_id].hp==46,"partial dismantle and injury survive reload")
	check(not region.strip_prop(prop_id,bag).is_empty() and not region.targets.has(prop_id),"full dismantle removes prop")
	region.remove_threat(zombie_id)
	stream.unload_region(sample)
	stream.load_region(sample)
	region=stream.regions[sample]
	check(not region.targets.has(prop_id) and not region.threats.has(zombie_id),"removed object and zombie never return")
	var row:Dictionary=fleet.records[car_id]
	row.scrapped=true
	row.fuel=0.0
	fleet.reconcile()
	check(not fleet.cars.has(car_id) and Data.valid(fleet.snapshot()),"new car tombstone valid")
	var restored:=Fleet.new()
	root.add_child(restored)
	restored.setup(stream,fleet.snapshot())
	check(restored.records[car_id].scrapped and not restored.cars.has(car_id),"scrapped field car never respawns on save load")
	check(not Data.field_valid("field_0_0_0") and not Data.field_valid("field_4_4_2") and not Population.valid_infected_id("zombie_8") and Salvage.steps("salvage_pallet@6")==0,"out of range ids rejected")
	print("Population distribution: %d checks, %d failures."%[checks,failures])
	quit(1 if failures else 0)
