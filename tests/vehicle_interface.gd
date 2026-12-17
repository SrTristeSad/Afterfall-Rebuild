extends SceneTree
const Data=preload("res://systems/vehicles/vehicle_data.gd")
const Inventory=preload("res://systems/inventory/inventory.gd")
const HUD=preload("res://interfaces/hud.gd")
const Dashboard=preload("res://interfaces/vehicle_dashboard.gd")
var checks:int=0
var failures:int=0
var hud:CanvasLayer
var actions:Array=[]
func _initialize()->void: call_deferred("run")
func check(ok:bool,message:String)->void:
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL: "+message)
func button(text:String,prefix:bool=false)->Button:
	for node in hud.list.find_children("*","Button",true,false):
		if (node.text.begins_with(text) if prefix else node.text==text): return node
	return null
func named(key:String)->Button:
	return hud.list.find_child(key,true,false) as Button
func run()->void:
	hud=HUD.new()
	root.add_child(hud)
	root.size=Vector2i(1280,720)
	var row:=Data.create("sedan_0",Vector3.ZERO)
	var bag:=Inventory.new()
	var cargo:=Inventory.new()
	bag.add_record("used_vehicle_battery",1,6450)
	bag.change({"fuel_can":1,"salvage_wrench":1,"vehicle_battery":1})
	row.components.battery=0.0
	row.fuel=0.0
	var before:=row.duplicate(true)
	var stock:=bag.slots_snapshot()
	hud.vehicle_action.connect(func(action:String,key:String)->void: actions.append([action,key]))
	hud.open_vehicle(row,cargo,bag,0)
	await process_frame
	await process_frame
	check(hud.panel.size.x==720.0 and hud.list.size.y<=hud.list.get_parent().size.y,"standard overview fits compact panel without scrolling")
	check(named("Issue_battery")!=null and named("Issue_tank_fuel")!=null,"real faults are direct interactive destinations")
	check(button("Reparar",true)==null and button("Instalar nova",true)==null and button("Equipar chave",true)==null,"no component operations or salvage noise on the overview")
	check(button("Entrar no veículo")!=null and button("Porta-malas",true)!=null,"quick access to driving and cargo")
	named("Issue_battery").pressed.emit()
	check(hud.vehicle_focus=="battery" and hud.heading.text=="Bateria" and button("‹ Visão geral")!=null,"fault opens only the affected piece and returns to overview")
	check(button("Reparar",true)==null and button("Instalar nova",true)!=null,"absent battery displays installation not repair")
	var used:=button("Instalar usada",true)
	check(used!=null and not used.disabled,"condition-bearing donor battery visible")
	if used!=null: used.pressed.emit()
	check(actions.size()==1 and actions[0]==["install_used","battery:0"],"used installation dispatches exact physical slot")
	check(row==before and bag.slots_snapshot()==stock,"navigation and previews are read-only")
	button("‹ Visão geral").pressed.emit()
	button("Rodas e chassi").pressed.emit()
	check(hud.list.find_children("Part_*","Button",true,false).size()==7 and button("Reparar",true)==null,"wheel group has seven compact inspection cards")
	named("Part_tire_fl").pressed.emit()
	check(hud.heading.text==Data.component_name("tire_fl") and button("‹ Rodas e chassi")!=null,"component navigation returns to its group")
	hud.open_vehicle(row,cargo,bag,3)
	named("Part_hood").pressed.emit()
	check(button("Abrir / fechar")!=null and button("Retirar para o chão")!=null,"hinged panels retain opening and stripping")
	check(button("Retirar para o chão").disabled,"wrench still required for removal")
	hud.vehicle_tool_ready=true
	hud.open_vehicle_component(row,cargo,bag,"hood")
	check(not button("Retirar para o chão").disabled,"equipped wrench unlocks panel removal")
	row.components.chassis=0.0
	Data.mark_removed(row,"hood")
	hud.open_vehicle(row,cargo,bag,0)
	check(button("Retirar Capô")==null and button("Entrar no veículo")==null,"wreck hides already removed parts and entry")
	check(button("Desmontar definitivamente…").disabled,"shell blocked while external pieces remain")
	for key in Data.STRIP_OUTPUT.keys()+Data.PANEL_PARTS.keys(): Data.mark_removed(row,key)
	hud.open_vehicle(row,cargo,bag,0)
	check(not button("Desmontar definitivamente…").disabled,"finished wreck can be confirmed for removal")
	check(Dashboard.priority_warning({"fuel":5.0,"component_warning":"MOTOR DANIFICADO"})=="MOTOR DANIFICADO","dashboard prioritizes mechanical warning")
	check(Dashboard.priority_warning({"fuel":0.0,"component_warning":"SEM COMBUSTÍVEL"})=="Sem combustível","fuel displayed once")
	check(Dashboard.priority_warning({"fuel":80.0,"component_warning":""})=="","healthy moving vehicle no informational alert")
	hud.open_inventory(bag,null)
	await process_frame
	await process_frame
	check(hud.panel.size.x==940.0,"inventory restores original wide panel")
	hud.queue_free()
	await process_frame
	await process_frame
	print("Vehicle interface: %d checks, %d failures."%[checks,failures])
	quit(1 if failures else 0)
