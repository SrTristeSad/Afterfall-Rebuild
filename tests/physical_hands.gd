extends SceneTree
const Inventory=preload("res://systems/inventory/inventory.gd")
const Gear=preload("res://systems/inventory/equipment.gd")
const Player=preload("res://actors/player/player.gd")
const Main=preload("res://scenes/main.gd")
const Needs=preload("res://systems/survival/needs.gd")
var checks:int=0
var failures:int=0

func _initialize()->void:
	call_deferred("run")

func check(ok:bool,message:String)->void:
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL: "+message)

func run()->void:
	var bag:=Inventory.new()
	var gear:=Gear.new()
	bag.add_record("axe",1,12)
	bag.add_record("axe",1,80)
	bag.change({"apple":2,"wood":3,"backpack":1})
	var original:Dictionary=bag.contents
	check(gear.quick_count()==2 and bag.capacity==12,"two physical hand slots, capacity unchanged")
	check(gear.activate(bag,0) and gear.active_index(bag,"axe")==0 and gear.support_index(bag,"axe")==1,"exact main and support")
	bag.wear(gear.active_index(bag,"axe"),4)
	check(bag.slot(0).condition==8 and bag.slot(1).condition==80,"wear only selected copy")
	check(bag.move_slot(bag,0,1,1) and bag.slot(0).condition==80 and bag.slot(1).condition==8,"swap same model with individual condition")
	gear.switch_hand(bag)
	check(gear.selected==1 and gear.active_index(bag,"axe")==1,"Q swaps actual hands")
	check(gear.equip(bag,"backpack") and gear.quick_count()==8 and bag.capacity==20,"pack exposes eight existing physical slots")
	gear.cycle(bag,1)
	check(gear.selected==2 and gear.active_item(bag)=="apple" and bag.amount("apple")==2,"wheel selects food without consuming")
	var needs:=Needs.new()
	needs.food=25
	check(needs.consume(bag,"apple",gear.selected) and bag.slot(2).qty==1,"explicit consumption from selected slot")
	bag.organize(gear.quick_count())
	check(bag.slot(0).condition==80 and bag.slot(1).condition==8 and bag.slot(2).qty==1,"organize leaves hands untouched")
	var saved:=gear.snapshot()
	var restored:=Gear.new()
	check(restored.restore(saved,bag) and restored.selected==2,"new save restores selected material")
	var legacy:=Gear.new()
	var oldbag:=Inventory.new()
	oldbag.add_record("axe",1,12)
	oldbag.add_record("axe",1,80)
	oldbag.change({"apple":2,"wood":3,"backpack":1})
	check(legacy.restore({"hand":"axe","backpack":"","torso":"","quick":["apple","axe","",""]},oldbag),"legacy four references migrate")
	check(oldbag.contents==original and legacy.active_item(oldbag)=="axe" and oldbag.slot(legacy.selected).condition==80,"migration conserves counts and valid equipped tool")
	check(legacy.support_item(oldbag)=="apple","legacy assigned food survives migration")
	var main:=Main.new()
	main.setup_input()
	check(InputMap.has_action("quick_8") and InputMap.has_action("switch_hand"),"physical input actions registered")
	main.free()
	var player:=Player.new()
	root.add_child(player)
	player.set_physics_process(false)
	player.set_equipment("axe","","","axe","apple")
	check(is_instance_valid(player.held_first) and player.right_view.visible and player.left_view.visible,"original first-person arms with selected props")
	check(is_instance_valid(player.support_third) and player.axe_visual.visible,"third-person right and left wrist models")
	player.toggle_camera()
	check(not player.right_view.visible and not player.left_view.visible and player.model.visible,"third-person hides viewmodel")
	player.toggle_camera()
	player.servicing=true
	player.update_wrench_view()
	check(not player.right_view.visible and not player.support_third.visible,"repair camera hides held props")
	player.servicing=false
	player.update_wrench_view()
	player.set_equipment("","","","wood","apple")
	check(is_instance_valid(player.held_first) and is_instance_valid(player.held_third) and player.right_view.visible,"materials have held models too")
	player.queue_free()
	await process_frame
	print("Physical hands: %d checks, %d failures."%[checks,failures])
	quit(1 if failures>0 else 0)
