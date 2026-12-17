extends VBoxContainer
const Prefs = preload("res://core/settings/preferences.gd")
signal changed
var data: Dictionary
var selector: OptionButton
var sliders: Dictionary = {}
var shadows: CheckButton
var antialias: CheckButton
var limit: CheckButton
var feedback: Label

func setup() -> void:
	data = Prefs.values()
	add_theme_constant_override("separation",8)
	selector = OptionButton.new()
	for title in Prefs.NAMES:
		selector.add_item(title)
	add_child(selector)
	selector.item_selected.connect(select_profile)
	shadows=CheckButton.new()
	shadows.text="Sombras"
	add_child(shadows)
	shadows.toggled.connect(func(value:bool)->void:edit("shadows",value))
	add_slider("Distância das sombras (m)","distance",20,100,5)
	add_slider("Gotas de chuva visíveis","rain",0,360,20)
	add_slider("Vegetação decorativa (%)","shrubs",0,100,5)
	antialias=CheckButton.new()
	antialias.text="Antisserrilhado MSAA 2×"
	add_child(antialias)
	antialias.toggled.connect(func(value:bool)->void:edit("msaa",2 if value else 0))
	limit=CheckButton.new()
	limit.text="Limitar a 30 FPS (desmarcado: 60)"
	add_child(limit)
	limit.toggled.connect(func(value:bool)->void:edit("fps",30 if value else 60))
	add_slider("Sensibilidade da câmera","sensitivity",0.4,2.5,0.1)
	feedback=Label.new()
	feedback.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	add_child(feedback)
	sync()

func add_slider(title:String,key:String,minimum:float,maximum:float,step:float)->void:
	var label:=Label.new()
	label.text=title
	add_child(label)
	var slider:=HSlider.new()
	slider.min_value=minimum
	slider.max_value=maximum
	slider.step=step
	slider.custom_minimum_size.y=30
	add_child(slider)
	sliders[key]=slider
	slider.value_changed.connect(func(value:float)->void:edit(key,value))

func select_profile(index:int)->void:
	if Prefs.IDS[index]=="custom":
		data.profile="custom"
	else:
		var sensitivity:float=data.sensitivity
		data=Prefs.preset(Prefs.IDS[index])
		data.sensitivity=sensitivity
	commit()

func edit(key:String,value:Variant)->void:
	data[key]=value
	if key!="sensitivity":
		data.profile="custom"
	commit()

func commit()->void:
	var ok:=Prefs.save(data)
	data=Prefs.values()
	sync()
	feedback.text="Configurações salvas." if ok else "Aplicado nesta sessão; não foi possível salvar."
	changed.emit()

func sync()->void:
	selector.select(Prefs.IDS.find(data.profile))
	shadows.set_pressed_no_signal(data.shadows)
	antialias.set_pressed_no_signal(data.msaa==2)
	limit.set_pressed_no_signal(data.fps==30)
	for key in sliders:
		sliders[key].set_value_no_signal(float(data[key]))
