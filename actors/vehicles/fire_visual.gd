extends Node3D
## Lightweight continuous stylized fire, reconstructed from the saved timer.
func setup(size:Vector3)->void:
	var flame:=CPUParticles3D.new()
	add_child(flame)
	flame.position=Vector3(0,size.y*0.58,-size.z*0.22)
	flame.amount=36
	flame.lifetime=0.75
	flame.direction=Vector3.UP
	flame.spread=35.0
	flame.gravity=Vector3(0,1.4,0)
	flame.initial_velocity_min=0.7
	flame.initial_velocity_max=1.8
	flame.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
	flame.emission_box_extents=Vector3(size.x*0.36,0.13,size.z*0.26)
	flame.scale_amount_min=0.6
	flame.scale_amount_max=1.5
	var hot:=SphereMesh.new()
	hot.radius=0.23
	hot.height=0.46
	hot.radial_segments=8
	hot.rings=4
	var fire_material:=StandardMaterial3D.new()
	fire_material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	fire_material.albedo_color=Color("#ff952d")
	fire_material.emission_enabled=true
	fire_material.emission=Color("#ff6508")
	hot.material=fire_material
	flame.mesh=hot
	var smoke:=CPUParticles3D.new()
	add_child(smoke)
	smoke.position=flame.position+Vector3.UP*0.55
	smoke.amount=30
	smoke.lifetime=2.0
	smoke.direction=Vector3.UP
	smoke.spread=20.0
	smoke.gravity=Vector3(0,0.8,0)
	smoke.initial_velocity_min=0.6
	smoke.initial_velocity_max=1.3
	smoke.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
	smoke.emission_box_extents=Vector3(size.x*0.28,0.1,size.z*0.2)
	smoke.scale_amount_min=0.75
	smoke.scale_amount_max=1.8
	var cloud:=SphereMesh.new()
	cloud.radius=0.34
	cloud.height=0.68
	cloud.radial_segments=8
	cloud.rings=4
	var dark:=StandardMaterial3D.new()
	dark.albedo_color=Color("#36302d")
	dark.roughness=1.0
	cloud.material=dark
	smoke.mesh=cloud
	var lamp:=OmniLight3D.new()
	add_child(lamp)
	lamp.position=flame.position
	lamp.light_color=Color("#ff8637")
	lamp.light_energy=1.7
	lamp.omni_range=5.5
