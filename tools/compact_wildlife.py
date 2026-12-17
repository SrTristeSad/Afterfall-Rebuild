import json,base64,struct
from pathlib import Path
import sys
name=sys.argv[1] if len(sys.argv)>1 else 'Deer'
source=Path('../Dead-Harvest/assets/wildlife')/(name+'.gltf')
d=json.loads(source.read_text())
d['animations']=[a for a in d['animations'] if a['name'] in ['Idle','Walk','Gallop','Eating','Death','Attack','Attack_Headbutt']]
used=set()
for m in d['meshes']:
 for p in m['primitives']:
  used.update(p['attributes'].values())
  if 'indices' in p:used.add(p['indices'])
for s in d['skins']:used.add(s['inverseBindMatrices'])
for a in d['animations']:
 for s in a['samplers']:used.update((s['input'],s['output']))
# Compress baked animation samples to about 10 Hz, preserving endpoints.
# Shared time tracks are sampled consistently with their output tracks.
raw=base64.b64decode(d['buffers'][0]['uri'].split(',')[1])
overrides={}
original_counts=[a["count"] for a in d["accessors"]]
def read_acc(i):
 a=d['accessors'][i];v=d['bufferViews'][a['bufferView']]
 width={'SCALAR':1,'VEC3':3,'VEC4':4}[a['type']]
 start=v.get('byteOffset',0)+a.get('byteOffset',0)
 return list(struct.iter_unpack('<'+'f'*width,raw[start:start+original_counts[i]*width*4]))
for anim in d['animations']:
 for sample in anim['samplers']:
  i,o=sample['input'],sample['output']
  times,vals=read_acc(i),read_acc(o)
  last=len(vals)-1
  indexes=sorted(set(range(0,last+1,3))|{last})
  for idx,values in [(i,times),(o,vals)]:
   a=d['accessors'][idx];subset=[values[j] for j in indexes]
   overrides[idx]=b''.join(struct.pack('<'+'f'*len(v),*v) for v in subset)
   a['count']=len(subset)
   if 'min' in a:a['min']=[min(v[k] for v in subset) for k in range(len(subset[0]))]
   if 'max' in a:a['max']=[max(v[k] for v in subset) for k in range(len(subset[0]))]
ids=sorted(used); remap={old:i for i,old in enumerate(ids)}
for m in d['meshes']:
 for p in m['primitives']:
  p['attributes']={k:remap[v] for k,v in p['attributes'].items()}
  if 'indices'in p:p['indices']=remap[p['indices']]
for s in d['skins']:s['inverseBindMatrices']=remap[s['inverseBindMatrices']]
for a in d['animations']:
 for s in a['samplers']:s['input']=remap[s['input']];s['output']=remap[s['output']]
b=base64.b64decode(d['buffers'][0]['uri'].split(',')[1]); views=d['bufferViews']; data=bytearray(); newviews=[]; newacc=[]
for i in ids:
 a=d['accessors'][i];v=views[a['bufferView']].copy()
 off=v.get('byteOffset',0);length=v['byteLength']
 while len(data)%4:data.append(0)
 chunk=overrides.get(i,b[off:off+length]);v['byteOffset']=len(data);v['byteLength']=len(chunk);data.extend(chunk)
 a['bufferView']=len(newviews);newviews.append(v);newacc.append(a)
while len(data)%4:data.append(0)
d['accessors']=newacc;d['bufferViews']=newviews;d['buffers']=[{'byteLength':len(data)}]
j=json.dumps(d,separators=(',',':')).encode()
while len(j)%4:j+=b' '
glb=struct.pack('<4sII',b'glTF',2,12+8+len(j)+8+len(data))+struct.pack('<I4s',len(j),b'JSON')+j+struct.pack('<I4s',len(data),b'BIN\0')+data
(Path('assets/wildlife')/(name+'.glb')).write_bytes(glb)
print(name+' compact GLB:',len(glb),'bytes,',len(d['animations']),'animations')
