"""Compact exported modular GLBs, preserving all changing tracks and opaque source garments."""
import pathlib,struct,json,hashlib,math
for p in pathlib.Path('assets/characters/modular').glob('*.glb'):
 raw=p.read_bytes();n=struct.unpack_from('<I',raw,12)[0];d=json.loads(raw[20:20+n]);b=raw[28+n:]
 # The source FBX imports its solid materials as alpha zero in Blender 4.3.
 # These are solid untextured garments; restore the intended opaque shading.
 for mat in d.get('materials',[]):
  mat.pop('alphaMode',None);mat.pop('alphaCutoff',None)
  mat['pbrMetallicRoughness']['baseColorFactor'][3]=1.0
 aa=d['accessors']; vv=d['bufferViews']; nodes=d['nodes']
 def data(i):
  a=aa[i];v=vv[a['bufferView']];n={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4,'MAT4':16}[a['type']]
  assert a['componentType']==5126 and v.get('byteStride',n*4)==n*4
  return list(struct.iter_unpack('<'+'f'*n,b[v.get('byteOffset',0)+a.get('byteOffset',0):v.get('byteOffset',0)+a.get('byteOffset',0)+a['count']*n*4]))
 removed=0
 for anim in d['animations']:
  new=[];samp=[];mapping={}
  for ch in anim['channels']:
   si=ch['sampler']; s=anim['samplers'][si]; target=ch['target']; name=target['path'];node=nodes[target['node']]
   rest=node.get(name,{'translation':[0,0,0],'rotation':[0,0,0,1],'scale':[1,1,1]}[name])
   vals=data(s['output'])
   if 'matrix' not in node and all((max(abs(x-y) for x,y in zip(v,rest))<1e-5 or (name=='rotation' and max(abs(x+y) for x,y in zip(v,rest))<1e-5)) for v in vals):
    removed+=1;continue
   if si not in mapping:mapping[si]=len(samp);samp.append(s)
   ch['sampler']=mapping[si];new.append(ch)
  anim['channels']=new;anim['samplers']=samp
 # Keep exact geometry and animation data; remove orphan accessor/views, dedup identical views.
 used=set()
 for m in d['meshes']:
  for prim in m['primitives']:
   used.update(prim['attributes'].values());used.add(prim['indices'])
 for skin in d['skins']:used.add(skin['inverseBindMatrices'])
 for anim in d['animations']:
  for s in anim['samplers']:used.update([s['input'],s['output']])
 accmap={};newacc=[];newviews=[];viewmap={};binout=bytearray();vhash={};ahash={}
 for i in sorted(used):
  a=aa[i].copy();vi=a['bufferView'];v=vv[vi].copy()
  if vi not in viewmap:
   off=v.get('byteOffset',0);chunk=b[off:off+v['byteLength']];key=(hashlib.sha256(chunk).digest(),json.dumps({k:val for k,val in v.items() if k!='byteOffset'},sort_keys=True))
   if key in vhash: viewmap[vi]=vhash[key]
   else:
    while len(binout)%4:binout.append(0)
    v['byteOffset']=len(binout);binout.extend(chunk);viewmap[vi]=len(newviews);vhash[key]=len(newviews);newviews.append(v)
  a['bufferView']=viewmap[vi];k=json.dumps(a,sort_keys=True)
  if k in ahash:accmap[i]=ahash[k]
  else:accmap[i]=len(newacc);ahash[k]=len(newacc);newacc.append(a)
 for m in d['meshes']:
  for prim in m['primitives']:
   prim['attributes']={k:accmap[v] for k,v in prim['attributes'].items()};prim['indices']=accmap[prim['indices']]
 for skin in d['skins']:skin['inverseBindMatrices']=accmap[skin['inverseBindMatrices']]
 for anim in d['animations']:
  for s in anim['samplers']:s['input']=accmap[s['input']];s['output']=accmap[s['output']]
 while len(binout)%4:binout.append(0)
 d['bufferViews']=newviews;d['accessors']=newacc;d['buffers']=[{'byteLength':len(binout)}]
 j=json.dumps(d,separators=(',',':')).encode()
 while len(j)%4:j+=b' '
 out=struct.pack('<4sII',b'glTF',2,28+len(j)+len(binout))+struct.pack('<I4s',len(j),b'JSON')+j+struct.pack('<I4s',len(binout),b'BIN\0')+binout
 print(p.name,len(raw),'->',len(out),'removed rest tracks',removed)
 p.write_bytes(out)
