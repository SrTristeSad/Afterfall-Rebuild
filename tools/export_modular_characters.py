"""Run from the project root with Blender 4.3+:
blender -b --python tools/export_modular_characters.py -- /path/to/individual/FBX
Original source: Quaternius Ultimate Modular Men (Feb 2022), CC0.
Only the three selected outfits are exported. Artwork and rig are preserved.
Then run python3 tools/compact_modular_characters.py to compact rest tracks and restore opacity.
"""
import bpy
import math
import sys
from pathlib import Path
from mathutils import Vector, Quaternion

source = Path(sys.argv[sys.argv.index("--") + 1])
output = Path("assets/characters/modular").resolve()
output.mkdir(parents=True, exist_ok=True)
clips = {"Idle":"Idle","Walk":"Walk","Run":"Run","Punch_Right":"Punch",
         "Sword_Slash":"SwordSlash","HitRecieve":"ReceiveHit","Death":"Death",
         "Interact":"Interact"}

def aim_bone(rig, bone, child, target):
    p = rig.pose.bones[bone]
    origin = p.matrix.translation
    old = rig.pose.bones[child].matrix.translation - origin
    new = target - origin
    if old.length < 1e-5 or new.length < 1e-5:
        return
    matrix = old.normalized().rotation_difference(new.normalized()).to_matrix().to_4x4() @ p.matrix
    matrix.translation = origin
    p.matrix = matrix
    bpy.context.view_layer.update()

def crouch_pose(rig, depth=.43):
    bones = rig.pose.bones
    feet = {s: bones["Foot."+s].matrix.copy() for s in ("L","R")}
    body = bones["Body"]
    m = body.matrix.copy(); m.translation.z -= depth; m.translation.y += .08
    body.matrix = m
    bpy.context.view_layer.update()
    for s in ("L","R"):
        upper, lower, foot = ("UpperLeg."+s,"LowerLeg."+s,"Foot."+s)
        hip = bones[upper].matrix.translation
        goal = feet[s].translation
        l1 = (bones[lower].matrix.translation - hip).length
        l2 = (bones[foot].matrix.translation - bones[lower].matrix.translation).length
        direction = goal - hip
        d = max(.05,min(direction.length,l1+l2-.001))
        direction.normalize()
        axis = Vector((0,-1,0))
        axis -= direction * axis.dot(direction)
        if axis.length < .001: axis=Vector((1,0,0))
        axis.normalize()
        along=(l1*l1-l2*l2+d*d)/(2*d)
        height=math.sqrt(max(0,l1*l1-along*along))
        knee=hip+direction*along+axis*height
        aim_bone(rig,upper,lower,knee)
        aim_bone(rig,lower,foot,goal)
        bones[foot].matrix=feet[s]
        bpy.context.view_layer.update()

def infected_pose(rig, phase):
    bones=rig.pose.bones
    for s,sign in (("L",1),("R",-1)):
        a,b,c="UpperArm."+s,"LowerArm."+s,"Wrist."+s
        shoulder=bones[a].matrix.translation
        # Crooked forward reach; opposite arm swing produces an uneven gait.
        elbow=shoulder+Vector((sign*.10,-.18,-.07+math.sin(phase+sign)*.04))
        wrist=elbow+Vector((sign*.025,-.21,.025+math.cos(phase+sign)*.04))
        aim_bone(rig,a,b,elbow)
        aim_bone(rig,b,c,wrist)

def bake(rig, original, name, modifier, frames=None):
    scene=bpy.context.scene
    frame_list=frames or list(range(int(original.frame_range[0]),int(original.frame_range[1])+1,2))
    if frames is None and frame_list[-1]!=int(original.frame_range[1]):frame_list.append(int(original.frame_range[1]))
    captured=[]
    for idx,f in enumerate(frame_list):
        rig.animation_data.action=original
        scene.frame_set(f)
        bpy.context.view_layer.update()
        modifier(rig,idx,len(frame_list))
        captured.append((f if frames is None else idx*3+1,{b.name:b.matrix_basis.copy() for b in rig.pose.bones}))
    action=bpy.data.actions.new(name)
    rig.animation_data.action=action
    for f,poses in captured:
        scene.frame_set(f)
        for b in rig.pose.bones:
            loc,rot,scale=poses[b.name].decompose()
            b.rotation_mode="QUATERNION"; b.location=loc;b.rotation_quaternion=rot;b.scale=scale
            for prop in ("location","rotation_quaternion","scale"):b.keyframe_insert(data_path=prop,frame=f,group=b.name)
    action.use_fake_user=True
    return action

def convert(name, target, infected):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.fbx(filepath=str(source/(name+".fbx")))
    rig=next(o for o in bpy.context.scene.objects if o.type=="ARMATURE")
    for obj in list(bpy.context.scene.objects):
        if obj.type=="MESH" and not any(part in obj.name for part in ("_Body","_Feet","_Head","_Legs")):
            bpy.data.objects.remove(obj,do_unlink=True)
    actions={a.name.rsplit("|",1)[-1]:a for a in bpy.data.actions}
    selected=[]
    for src,dst in clips.items():
        a=actions[src]
        if infected and src in ("Idle","Walk","Run"):
            a=bake(rig,a,dst,lambda rig,i,n:infected_pose(rig,2*math.pi*i/max(1,n-1)))
        else:a.name=dst
        selected.append(a)
    if not infected:
        selected.append(bake(rig,actions["Idle"],"Duck",lambda r,i,n:crouch_pose(r)))
        selected.append(bake(rig,actions["Walk"],"DuckWalk",lambda r,i,n:crouch_pose(r)))
        # Anticipation/airborne pose; physics controls actual jump height.
        selected.append(bake(rig,actions["Idle"],"Jump",lambda r,i,n:crouch_pose(r,.12+.1*math.sin(math.pi*i/max(1,n-1))),[1]*6))
    if infected:
        for mat in bpy.data.materials:
            nm=mat.name.lower()
            if not mat.use_nodes: continue
            node=next((n for n in mat.node_tree.nodes if n.type=="BSDF_PRINCIPLED"),None)
            if not node: continue
            socket=node.inputs["Base Color"]; c=list(socket.default_value)
            if "skin" in nm: c=[.235,.285,.205,1]
            elif "eye"==nm or nm.startswith("eye."): c=[.52,.57,.43,1]
            else:
                avg=sum(c[:3])/3
                c=[(.65*v+.35*avg)*.72 for v in c[:3]]+[1]
            socket.default_value=c;mat.diffuse_color=c
    # FBX opacity is incorrectly imported as zero on the solid materials.
    for mat in bpy.data.materials:
        if mat.use_nodes:
            node=next((n for n in mat.node_tree.nodes if n.type=="BSDF_PRINCIPLED"),None)
            if node:
                node.inputs["Alpha"].default_value=1.0
    rig.animation_data.action=None
    for a in list(bpy.data.actions):
        if a not in selected:bpy.data.actions.remove(a)
    for a in selected:a.use_fake_user=True
    # Export all chosen actions as separate clips; no embedded weapons or backpack.
    rig.animation_data.action=None
    for action in selected:
        track=rig.animation_data.nla_tracks.new()
        track.name=action.name
        strip=track.strips.new(action.name,1,action)
        action.id_root="OBJECT"
    bpy.context.scene.frame_set(1)
    bpy.ops.export_scene.gltf(filepath=str(output/(target+".glb")),export_format="GLB",
        export_animations=True,export_animation_mode="NLA_TRACKS",export_frame_step=3,
        export_optimize_animation_size=True,export_anim_single_armature=True,
        export_force_sampling=True,export_skins=True,export_yup=True)
    print("EXPORTED",target, (output/(target+".glb")).stat().st_size)

convert("Adventurer","Survivor",False)
convert("Worker","Infected_Worker",True)
convert("Casual_Hoodie","Infected_Hoodie",True)
