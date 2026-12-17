extends RefCounted
## Recolor the painted part of the existing texture, retaining trim, lamps,
## glass, shadows and rally decals. Material overrides are vehicle-local.
const Finish=preload("res://systems/vehicles/vehicle_finish.gd")
const BASE={"sedan_0":Color("#b8bac2"),"sedan_1":Color("#b89461"),"pickup_0":Color("#ebe0cc")}
static var texture_cache:Dictionary={}

static func recolor(source:Texture2D,id:String,key:String)->Texture2D:
	var cache_key:=id+":"+key
	if texture_cache.has(cache_key): return texture_cache[cache_key]
	var original:=source.get_image()
	if original==null: return source
	var img:=original.duplicate() as Image
	if img.is_compressed() and img.decompress()!=OK: return source
	img.convert(Image.FORMAT_RGBA8)
	var base:Color=BASE[id]
	var target:=Color(Finish.OPTIONS[key].color)
	for y in img.get_height():
		for x in img.get_width():
			var pixel:=img.get_pixel(x,y)
			# Match the original paint and its shaded variations, not trim.
			var factor:=pixel.get_luminance()/base.get_luminance()
			var expected:=Color(base.r*factor,base.g*factor,base.b*factor)
			var distance:=Vector3(pixel.r-expected.r,pixel.g-expected.g,pixel.b-expected.b).length()
			if factor>=0.46 and factor<=1.10 and distance<0.075:
				img.set_pixel(x,y,Color(clampf(target.r*factor,0,1),clampf(target.g*factor,0,1),clampf(target.b*factor,0,1),pixel.a))
	img.generate_mipmaps()
	var texture:=ImageTexture.create_from_image(img)
	texture_cache[cache_key]=texture
	return texture

static func apply(art:Node3D,id:String,key:String)->void:
	for node in art.find_children("*","MeshInstance3D",true,false):
		var mesh:=node as MeshInstance3D
		for i in mesh.get_surface_override_material_count():
			# Read imported mesh material rather than previous override; switching
			# colors must never recolor an already recolored texture.
			var original:=mesh.mesh.surface_get_material(i) as StandardMaterial3D
			if original==null or original.resource_name not in ["Body","Paint"]: continue
			if key=="original":
				mesh.set_surface_override_material(i,null)
				continue
			var coating:=original.duplicate() as StandardMaterial3D
			if original.albedo_texture:
				coating.albedo_texture=recolor(original.albedo_texture,id,key)
			else:
				coating.albedo_color=Color(Finish.OPTIONS[key].color)
			mesh.set_surface_override_material(i,coating)
