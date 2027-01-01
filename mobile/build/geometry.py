"""Offline geometry compiler. Read the same Blender exports as Godot.

Spatial units and joint axes are unchanged. Each actor has a palette, a
lower-detail travel model and a closeup, all driven by the same poses.
Only this build step depends on native meshoptimizer (never on the device).
"""
import argparse
import ctypes as C
from functools import lru_cache
import json
import os
import struct
from pathlib import Path
import zlib

import numpy as np

HERE = Path(__file__).resolve().parents[1]
GAME = HERE.parent / "game"
MODELS = {p.stem: p for p in (GAME / "assets").glob("*/*.glb")}
MODELS["gifts"] = HERE / "art/gifts.glb"
HOMECOMING = os.environ.get("HARBOUR_STORY") == "homecoming"
if HOMECOMING:
    MODELS["dockside"] = HERE / "art/dockside.glb"
    MODELS["lightkeeper"] = HERE / "art/lightkeeper.glb"
    MODELS["birthday"] = HERE / "art/birthday.glb"
    MODELS["starpost"] = HERE / "art/starpost.glb"

# Identifiers within the 4th component of the normal, not draw calls.
MATERIAL = {"Glass":1, "Brass":2, "Glow":3, "Leaves":4, "Hair":5,
            "Bonnet":6, "Costume":7, "Crown":8, "Canopy":9, "Portrait":10,
            "Feather":11, "Cloth":12, "Lotus":13, "Rush":14, "Woods":15, "Far":18}
ACTORS = ("man", "lin", "tao", "lan", "pu", "gu", "zhu", "su")


class Simplify:
    def __init__(self, lib):
        opt = C.CDLL(str(lib))
        p, u, s, f = C.c_void_p, C.c_uint, C.c_size_t, C.c_float
        self.simplify = opt.meshopt_simplifyWithAttributes
        self.simplify.argtypes = [p,p,s,p,s,s,p,s,p,s,p,s,f,u,p]
        self.simplify.restype = s
        self.cache = opt.meshopt_optimizeVertexCache
        self.cache.argtypes = [p,p,s,s]
        self.cache.restype = None

    def reduce(self, part, budget):
        pos, normal, color, mat, uv, joints, idx = part
        if 0 < budget < len(idx) // 3:
            out = np.empty_like(idx)
            # Weight creases and colour borders. Prune disconnected crumbs,
            # permitting lone corners on Blender's hard-normal splits to weld.
            attr = np.ascontiguousarray(np.column_stack([normal, color]), np.float32)
            weights = np.array([.025]*3 + [.058]*3 + [.019], np.float32)
            count = self.simplify(out.ctypes.data, idx.ctypes.data, idx.size, pos.ctypes.data,
                                  len(pos), 12, attr.ctypes.data, 28, weights.ctypes.data,
                                  len(weights), None, int(budget)*3, .56, 8|32|64, None)
            if count >= 9:
                idx = out[:count]
        return pos, normal, color, mat, uv, joints, idx

    def combine(self, parts):
        # Compact and arrange the vertices in the order they will be used.
        cursor = 0
        arrays = [[] for _ in range(7)]
        for part in parts:
            for group, col in zip(arrays[:-1], part[:-1]):
                group.append(col)
            arrays[-1].append(part[-1] + cursor)
            cursor += len(part[0])
        raw = np.concatenate(arrays[-1]).astype(np.uint32)
        idx = np.empty_like(raw)
        self.cache(idx.ctypes.data, raw.ctypes.data, len(raw), cursor)
        used, first = np.unique(idx, return_index=True)
        gather = used[first.argsort()]
        lookup = np.empty(cursor, np.uint32)
        lookup[gather] = np.arange(len(gather))
        assert len(gather) <= 65535
        return [np.concatenate(c)[gather] for c in arrays[:-1]] + [lookup[idx]]


def islands(size,idx):
    owner=np.arange(size,dtype=np.int32)
    tri=idx.reshape(-1,3)
    for _ in range(size):
        root=owner[tri].min(axis=1)
        last=owner.copy()
        for edge in tri.T:np.minimum.at(owner,edge,root)
        owner=owner[owner]
        if np.array_equal(owner,last):return owner
    raise ValueError("mesh island grouping did not converge")


def warm_material(mat,skin,rig,color,idx):
    # The exported Costume combines sleeves, bare forearms and fingers.
    # Resolve whole connected surfaces before simplifying. Wrist and finger
    # bends then keep a common material, with no tint seam at their joints.
    names=np.take([row[0] for row in rig],skin[:,0])
    owner=islands(len(mat),idx)
    hands=np.isin(names,['HandL','HandR'])
    key=np.median(color[hands,:3],axis=0)
    warm=np.unique(owner[hands|(names=="Neck")]).tolist()
    legs=np.isin(names,['CalfL','CalfR','ThighL','ThighR'])
    for mesh in np.unique(owner[legs]):
        rgb=np.median(color[owner==mesh,:3],axis=0)
        if np.linalg.norm(key-rgb)<.035:warm.append(mesh)
    mat[np.isin(owner,warm),0]=16


class Glb:
    def __init__(self, name):
        self.name = name
        raw = MODELS[name].read_bytes()
        assert raw[:4] == b'glTF'
        size = struct.unpack_from("<I", raw, 12)[0]
        self.d = json.loads(raw[20:20+size])
        self.buf = raw[28+size:]
        self.groups = {}
        self.nodes = self.d['nodes']
        for n in self.nodes:
            if "mesh" not in n:
                continue
            assert not {"scale","rotation","matrix","translation"}.intersection(n), n["name"]
            key = n["name"].partition("_")[0]
            for p in self.d["meshes"][n["mesh"]]["primitives"]:
                self.groups.setdefault(key, []).append((n["name"],p))
        self.actor = name in ACTORS

    def rig(self):
        bones = self.d["skins"][0]["joints"]
        lookup = {i:j for j,i in enumerate(bones)}
        parent = {c:i for i,n in enumerate(self.nodes) for c in n.get("children", [])}
        rig = []
        for i, bone in enumerate(bones):
            node = self.nodes[bone]
            assert not {"rotation","scale","matrix"}.intersection(node)
            up = lookup.get(parent.get(bone), -1)
            assert up < i
            rig.append([node["name"], up] +
                       [round(x,6) for x in node.get("translation",[0.,0.,0.])])
        return rig

    def read(self, i):
        a = self.d['accessors'][i]
        v = self.d['bufferViews'][a['bufferView']]
        dt = {5121:'u1',5123:'<u2',5125:'<u4',5126:'<f4'}[a["componentType"]]
        length = {"VEC2":2,"VEC3":3,"VEC4":4,"SCALAR":1}[a["type"]]
        step = np.dtype(dt).itemsize
        offset = v.get("byteOffset",0)+a.get("byteOffset",0)
        arr = np.ndarray((a["count"],length), dt, self.buf, offset,
                         (v.get("byteStride", length*step),step))
        if a.get("normalized"):
            return arr.astype(np.float32) / np.float32(np.iinfo(dt).max)
        return np.ascontiguousarray(arr)

    def group(self, name):
        for surf, primitive in self.groups[name]:
            attr = primitive["attributes"]
            pos = self.read(attr["POSITION"])
            normal = self.read(attr["NORMAL"])
            color = self.read(attr["COLOR_0"])
            if color.shape[1] == 3:
                color = np.column_stack([color, np.ones(len(pos), np.float32)])
            # Keep the same colour space as our unshaded Godot shaders.
            color = color.copy()
            color[:,:3] = np.maximum(0., 1.055*np.maximum(1e-7,color[:,:3])**(1./2.4)-.055)
            kind = surf if self.actor else surf.partition("_")[2].split(".")[0]
            # On homecoming day the metalwork comes with a plain strip of
            # sea-glass paper. Only the separately purchased silk is red.
            if HOMECOMING and self.name=="things" and name in ("Clapper","Copper") and kind=="Cloth":
                coral = color[:,1] < color[:,0]*.74
                color[coral,:3] = (.448,.853,.789)
            # The tower glazing is unlit until the new bulb is installed.
            # Preserve the old sunlit colour for the multi-day edition.
            if HOMECOMING and self.name=="landmarks" and name=="Beacon" and kind=="Glass":
                high = pos[:,1] > 8.4
                color[high,:3] = (.094,.197,.228)
                if high.all():
                    kind="Frame"
            mat = np.full((len(pos),1), MATERIAL.get(kind,0), np.uint8)
            uv = np.zeros((len(pos),2), np.float32)
            if kind in ('Portrait','Hair') and 'TEXCOORD_1' in attr:
                uv = self.read(attr['TEXCOORD_1'])
            elif (kind in ("Canopy", "Woods") or self.name=="keepsakecity") and "TEXCOORD_0" in attr:
                uv = self.read(attr['TEXCOORD_0'])
            if self.name=="skywhale":
                if kind=="Halo":
                    continue
                # Use a dedicated shader so the glass seat IDs survive even
                # in the tiny version of the show. Material channel is int8.
                layers="Washi Frame Spec Blink Glass Wing WingGold Fluke FlukeGold Cabin Lamplight".split()
                mat.fill(layers.index(kind))
                if kind=='Glass':
                    uv = self.read(attr['TEXCOORD_0']).copy()
                    uv[:,0] = (np.floor(uv[:,0])+.5)*.01
            skin = np.zeros((len(pos),3), np.uint8)
            if self.actor:
                j = self.read(attr["JOINTS_0"])
                w = self.read(attr["WEIGHTS_0"])
                order = np.argsort(-w,axis=1)[:,:2]
                top = np.take_along_axis(w,order,1)
                skin[:,:2] = np.take_along_axis(j,order,1)
                skin[:,2] = np.rint(top[:,1]*255/np.maximum(top.sum(1),1e-6)).astype(np.uint8)
                skin[skin[:,2]==0,1] = skin[skin[:,2]==0,0]
            idx = self.read(primitive["indices"]).astype(np.uint32).reshape(-1)
            assert len(idx)%3 == 0 and np.isfinite(pos).all() and idx.max()<len(pos)
            if self.actor and kind=="Costume":
                warm_material(mat,skin,self.rig(),color,idx)
            yield pos, normal, color, mat, uv, skin, idx


@lru_cache(maxsize=12)
def glb(name):
    return Glb(name)


def delta16(a):
    d = np.diff(a.astype(np.int32), axis=0, prepend=np.int32(0))
    d = (d + 32768) % 65536 - 32768
    # Zigzag followed by byte planes. Keep the decoder small for WebView.
    q = ((d<<1) ^ (d>>31)).astype("<u2")
    return q.astype('u1').T.tobytes() + (q >> 8).astype('u1').T.tobytes()


def bounds(pos):
    lo = np.floor(pos.min(axis=0).astype(float)*1e5)/1e5
    hi = np.ceil(pos.max(axis=0).astype(float)*1e5)/1e5
    return lo,hi


def split_corners(part,bits):
    """Restore surface shading after a permissive edge collapse."""
    pos,normal,colour,mat,uv,skin,idx=part
    tris=idx.reshape(-1,3)
    lo,hi=bounds(pos)
    step=np.maximum((hi-lo)/((1<<bits)-1),1e-7)
    coords=lo+step*np.rint((pos-lo)/step)
    a,b,c=coords[tris].transpose(1,0,2)
    face=np.cross(b-a,c-a)
    size=np.linalg.norm(face,axis=1)
    face/=np.maximum(size,1e-12)[:,None]
    against=np.sum(face[:,None,:]*normal[tris],axis=2)
    # Clear only misaligned normals on visible geometry. Ignore quantized
    # zero-area faces and intentionally up-facing grass strips.
    flip=(against<.19)&(size[:,None]>1e-8)&~np.isin(mat[tris,0],(9,14,15,18))
    # Only split the affected corners. Average those on the same side of
    # a panel and keep both colors and bone weights at their source vertex.
    pack=np.argmax(abs(face),axis=1)
    pack=pack*2+(np.take_along_axis(face,(pack[:,None]),axis=1)[:,0]>0)
    where=np.nonzero(flip)
    orig=tris[where]
    remap,guide=np.unique(orig.astype(np.int64)*6+pack[where[0]],return_inverse=True)
    gids=remap//6
    corrected=np.zeros((len(remap),3))
    np.add.at(corrected,guide,face[where[0]])
    corrected/=np.maximum(np.linalg.norm(corrected,axis=1),1e-8)[:,None]
    field=np.vstack((normal,corrected.astype(np.float32)))
    indices=idx.copy()
    indices[flip.ravel()]=len(pos)+guide
    gather=np.r_[np.arange(len(pos)),gids]
    # Preserve draw order (notably the two prefixes used by the shop).
    # Number vertices by first use for the streaming reference decoder.
    used,first=np.unique(indices,return_index=True)
    take=used[first.argsort()]
    keys=gather[take]
    reorder=np.empty(len(gather),np.uint32)
    reorder[take]=np.arange(len(take))
    assert len(keys)<=65535
    return pos[keys],field[take],colour[keys],mat[keys],uv[keys],skin[keys],reorder[indices]


def references(indices):
    """A zero introduces the next distinct item, otherwise look backwards."""
    keys=indices.ravel().astype(np.int32)
    tip=np.r_[0,np.maximum.accumulate(keys[:-1])+1]
    assert np.all(tip>=keys) and tip.max()<=65535
    distance=tip-keys
    return distance.astype('u1').tobytes()+(distance>>8).astype('u1').tobytes()


def surfaces(xyzq,channels,uvq):
    """Share identical samples across hard edges. Normals stay independent."""
    packed=np.column_stack([xyzq,channels,uvq]).astype('<u2')
    rows=packed.view(np.dtype((np.void,packed.shape[1]*2))).ravel()
    _,first,alias=np.unique(rows,return_index=True,return_inverse=True)
    keep=first.argsort()
    lookup=np.empty(len(keep),np.uint32)
    lookup[keep]=np.arange(len(keep))
    order=lookup[alias]
    indices=first[keep]
    assert np.array_equal(packed,packed[indices[order]])
    return indices,order


def geometry_size(spec):
    nv,ni,_,_,fmt,m=spec
    return ni*2 + nv*(4 if m<nv else 2) + m*(11+3*(fmt&1)+2*(fmt&2))


def encode(part, actor, bits):
    part=split_corners(part,bits)
    pos,norm,color,mat,uv,skin,idx = part
    lo,hi = bounds(pos)
    lim = (1<<bits)-1
    scale = np.maximum((hi-lo) / lim, 1e-7)
    xyzq = np.rint((pos-lo)/scale).astype(np.uint16)
    # Octahedral normal; preserve hard edges and artist-painted colours.
    unit = norm / np.maximum(np.abs(norm).sum(1,keepdims=True),1e-6)
    o = np.where(unit[:,2:3]<0.,
                 (1.-abs(unit[:,1::-1])) * np.where(unit[:,:2]>=0.,1.,-1.),unit[:,:2])
    rgb = np.clip(np.rint(color*255),0,255).astype(np.uint8)
    # A few bits of ambient occlusion suffice under the painterly light.
    rgb[:,3] = np.minimum(255, np.rint(rgb[:,3]/8)*8)
    cols = [rgb, mat]
    if actor:
        cols.append(skin)
    has_uv = bool(uv.any())
    channels = np.column_stack(cols)
    uvq = np.clip(np.rint(uv*16383),0,16383).astype(np.uint16) if has_uv else np.empty((len(pos),0),np.uint16)
    samples,aliases=surfaces(xyzq,channels,uvq)
    octets = np.rint(o*127).astype('i1').T.tobytes()
    stream = delta16(xyzq[samples])+channels[samples].T.tobytes()
    if has_uv:
        stream += delta16(uvq[samples])
    if len(samples)<len(pos):
        stream += references(aliases)
    stream += octets + references(idx)
    spec = [len(pos),len(idx),lo.tolist(),[round(v,12) for v in scale],
            int(bool(actor))+2*int(has_uv)+4*int(bits==14),len(samples)]
    assert len(stream)==geometry_size(spec)
    return spec, stream


# Relative triangle budgets. The original materials remain in the same model.
HERO = dict(Costume=16400,Hair=12440,Trimming=2700,Bonnet=3760,
            Accents=3630,Findings=3760,Features=190,Portrait=3270)
PERCH = dict(Costume=7700,Hair=5840,Trimming=1100,Bonnet=2320,
             Accents=1600,Findings=1430,Features=160,Portrait=2160)
WALK = dict(Costume=2630,Hair=2120,Trimming=370,Bonnet=830,
            Accents=470,Findings=560,Features=54,Portrait=580)
FRIEND = dict(Costume=6270,Hair=1290,Trimming=380,Bonnet=530,
              Accents=340,Findings=840,Features=150,Portrait=1660)
FAR = dict(Costume=910,Hair=312,Trimming=85,Bonnet=170,
           Accents=72,Findings=185,Features=18,Portrait=240)

def builds(out):
    # This selection belongs to the volume. Leave all the other scenes in
    # the desktop and free-roam catalogues. The harbour uses the full-size
    # whale, but neither the toy town nor the clockwork theatre.
    inactive = {
        "milkround", "attic", "railway", "oldcoach", "keepsakecity",
        "windtheatre", "magiclantern", "seltzer", "lemon", "flowerboat",
        "pressure", "planish", "shortcrust",
    }
    for row in all_models():
        if HOMECOMING and row[0] in inactive:
            continue
        yield row


def all_models():
    # (asset library, group name, display name, faces, position bits)
    for name in ACTORS:
        for lod in [False,True]:
            budget = (WALK if lod else HERO) if name=="man" else (FAR if lod else FRIEND)
            if name in ('tao','pu','lan'):
                budget=dict(budget,Bonnet=(384 if lod else 0 if name=="tao" else 1670),Hair=(488 if lod else 1910))
            yield name, None, name+("Lo" if lod else ""),budget,14 if not lod else 12
    yield 'man', None, 'manMid', PERCH, 14
    # Low-power horizon, retaining the same materials and world transforms.
    for key,n in dict(Cliff=363,Reef=178,Cape=318,Ridge=217,Pigeon=408,
                      Lido=472,Dockyard=454).items():
        yield "orchard",key+"Mini","Haze"+key+"Mini",n,12
    # Tiny moving parts keep their colours, pivots and separate animations.
    # Use denser originals whenever the player gets to hold them up close.
    for src,models in (
        ('milkround',dict(LoafBag1=82,LoafBag2=82,BushelSeal=28)),
        ('goodmorning',dict(PaperFold=54,WindPost=128)),
        ('companions',dict(Gull=125,SailL=45,SailR=45)),
        ('things',dict(Pie=332,Roll=247,Pan=208,Shell=88,Basket=211,Copper=430,Parasol=824,
                       Seat=146,Daisies=128,Poppies=132,Lavender=131,Camp=237,Postbox=86)),
        ('honeysuckle',dict(Apiary=367)),
        ('veranda',dict(Teatable=420,Apricottea=209,Willowplate=106)),
        ('skywhale',dict(Starmaker=1115)),
    ):
        for key,n in models.items():
            yield src,key,key+"Tiny",n,12
    if HOMECOMING:
        for key,n in dict(Soroban=1780,CounterBead=160,SailLunch=3920,FirstLight=870,
                          Mooring=1360,SilkSample=1380,Letterpress=1310,BluePennant=460,
                          FlutedPaper=1620,PaperRim=420).items():
            yield "dockside", key, key, n, 14
        for key,n in dict(SignalBulb=2820, BlownBulb=2750, FirstStar=230, TideBell=2320, NightReef=2160,
                          LightIsle=2330, Fresnel=1600).items():
            yield "lightkeeper", key, key, n, 14
        for key,n in dict(SunCake=7160, WishStick=488, WishFire=116, CaptainChair=1130, PlaceSetting=1280,
                          ThreePlaces=1670, BirthdayDeck=2140, GoldenSail=396,
                          SideChair=1050, ShipMail=1050).items():
            yield "birthday", key, key, n, 14
        for key,n in dict(FreightPier=6520, CraneHead=1050, HoistLine=40, CraneClaw=336,
                          TartCrate=1710, RollCrate=1560, EarBanner=812, FoldMail=430,
                          PortLight=410, MillLight=410, PinFlower=1130, KiteTail=390, MillSiding=1930,
                          QuayCompass=783, PolePointer=172, TwoSuns=1290, Playbill=961).items():
            yield "starpost", key, key, n, 14
        # The same props at the far end of the pier and in the whale’s wake.
        yield "starpost", "Playbill", "PlaybillLo", 186, 12
        yield "lightkeeper", "FirstStar", "StarMote", 36, 12
        yield "birthday", "SideChair", "SideChairLo", 300, 12
        yield "birthday", "PlaceSetting", "PlaceSettingLo", 285, 12
    for src, bulk in TOWN.items():
        for entry, amount in bulk.items():
            key,_,alias = entry.partition("/")
            # The striped tower has two close-up shots in the lighthouse edition.
            # Keep the 22 iron balusters and the original hard colour seams.
            if HOMECOMING and entry=="Beacon":
                amount=8800
            yield src,key,alias or key,amount,14 if amount>=6000 else 12


TOWN = {
    "gifts": dict(GullBun=2090, FoldedBoat=820),
    "village": {**{"Oven/OvenLo":559,"Door/DoorLo":261,"Worktable/WorktableLo":662,"Awning/AwningLo":673},**{"Bakery/BakeryMid":12800,"Cupboard/CupboardLo":1540},**dict(Bakery=24480, Awning=1850, Oven=1410, Door=710, Worktable=1510,
                    Cupboard=8370, Coral=4260, Fern=3560, Blue=3620, Rose=3210)},
    "distance": {key+"/"+key+"Lo": amt for key, amt in zip(
        "Bakery Coral Fern Blue Rose Windmill Mill Jetty Wheel".split(),
        [3190,940,880,930,910,640,1070,1080,420])},
    "things":{**{"Bell/BellTiny":578,"Clapper/ClapperTiny":181,"Hook/HookTiny":250},**{'Parasol/ParasolLo':1520,'Shell/ShellLo':292,'Saltbread/SaltbreadLo':982,'Bell/BellLo':1590,'Clapper/ClapperLo':442,'Hook/HookLo':590,'Pie/PieLo':1200,'Roll/RollLo':824},**dict(Parasol=2650,Bell=13790,Clapper=2410,Blossom=2310,Copper=1730,Hook=3240,
                  Apricotgold=670,Dough=680,Saltbread=2430,Roll=4510,Pie=6050,Pan=754,
                  Board=352,Plate=590,Rolling=550,Basket=940,Shell=980,Coin=450,Heart=210,
                  Seat=430,Daisies=520,Poppies=510,Lavender=480,Postbox=201,Camp=950,Stepladder=1410)},
    "awning":dict(Sashtrack=1280,Sashturn=870,Sashcord=240,Sashpull=415,Sashhead=1630,Sashfoot=1390),
    "landmarks":{**{"Sluice/SluiceLo":976,"Elbow/ElbowLo":325,"Chute/ChuteLo":188,"Mossbank/MossbankLo":288,"Ferry/FerryLo":990,"Beacon/BeaconLo":753,"Yacht/YachtLo":260,"Skiff/SkiffLo":263},**dict(Mill=5570,Wheel=2680,Sack=610,Windmill=4510,Sails=930,Beacon=2230,
                     Sluice=6130,Elbow=2670,Chute=1670,Mossbank=2130,Sorrel=338,Intake=1320,Ratchet=870,SluiceWheel=1780,Jetty=4700,Skiff=880,Yacht=1010,
                     Ferry=6690,Fence=136,Streetlight=480,Stripes=208)},
    "companions":{**{n+"/"+n+"Lo":k for n,k in dict(EarL=113,EarR=113,Paw=151,Hind=162,Stare=218).items()},**{"Wheat/WheatLo":615,"Kitten/KittenLo":1320,"Plume/PlumeLo":300},**dict(Buckwheat=855,Wheat=2600,Kitten=5150,EarL=490,EarR=490,Stare=890,Paw=430,Hind=530,Plume=590,
                      Yellow=840,Pip=840,Gull=390,SailR=140,SailL=140,ButterL=142,ButterR=142,
                      Petal=66,Breeze=72,Post=148,Reed=430)},
    "orchard":{**{"Lime/LimeLo":659,"Golden/GoldenLo":623,"Oak/OakLo":643,"Apricot/ApricotLo":544,"Fruit/FruitLo":331,"Fir/FirLo":220,"Italian/ItalianLo":200},**dict(Lime=3080,Oak=3010,Golden=2950,Fruit=1170,Apricot=1480,
                   Fir=550,Italian=550,Brush=258,Bush=258,Rock0=80,Rock1=80,Rock2=80,
                   Slab0=68,Slab1=68,Slab2=68,Pave0=168,Pave1=157,Gravel0=191,
                   CliffMini=960,ReefMini=414,CapeMini=877,RidgeMini=544,PigeonMini=1160,
                   LidoMini=1370,DockyardMini=1270)},
    "hearth":dict(SunsetFan=3890,Tassel=252,Charcoal=1370),
    "frills":dict(Floret1=1170,Floret2=1630,Floret3=1290,Floret4=1410,Sweetcase=1370),
    "shortcrust":dict(Rollboard=930,Braiding=2980,Spiral=2220,PinDust=528),
    "shopfront":dict(Ledgercase=2050,Cashdrawer=701,Cipherring=974,Giltcat=1250,Doily=157,
                    Folds0=784,Folds1=721,Folds2=786,Folds3=697),
    "biscuit":dict(PinSpark=67),
    "wafer": dict(Streusel0=143,Streusel1=143,Streusel2=103,Drip=286),
    "goodmorning":dict(PaperPosy=620,PaperSun=442,PaperFold=340,WindPost=1080),
    "honeysuckle":dict(Apiary=1580,Honeykey=321,Bumble=307,Beefoil=97,Honeyjar=496,Dipper=576,RawHoney=374,Glazedrop=217,Gilded=346,Honeybus=1163,Tinywheel=247,Comblight=245),
    "veranda":dict(Teatable=3280,Apricottea=1690,Willowplate=490,Seabird=860,Bramble=840,Nestplate=418,
                     ServingPieA=1310,ServingPieB=1310,ServingRollA=890,ServingRollB=890,
                     FillingPieA=276,FillingPieB=276,FillingRollA=276,FillingRollB=276),
    "parlour":dict(Steeped=244),
    "attic":dict(Loft=6480,Desk=2740),
    "airmail":dict(Scarletmail=452,Indigomail=452,Dandelionmail=452,MailR=167,MailL=167),
    "planish":dict(Tinbench=1730,Peen=1890,Handbell=1120,Flatjaw=880,Keeper=1230,Portlid=511,Bail=670,Moneypurse=1310),
    "miniatures":dict(SmallCarp=1160,SmallSoda=1080,SmallTheatre=1120,SmallFlorist=1010,
                      SmallTram=920,SmallBench=380),
    "keepsakecity":{("Carillon"+k+"/Toy"+k):v for k,v in dict(
        Foot=6400,Key=1170,Barrel=620,Tine=43,Cog16=320,Cog11=236,Table=4010,
        Rosette=315,Bakery=7080,Captain=730,Baker=760,Chime=259,Loaf0=184,Loaf1=184,
        Station=2480,Market=141,Engine=841,Carriage=556,Wheels=231,Trestle=1740,
        Tram=690,Petals=610,Kiosk=2220,Theatre=2290,Whale=780,Lamp=80,Chart=2860,
        Stairs=602,Link=85,Steam=61,Foam=410,Swallow=890,
        **{"Rider"+str(i):218 for i in range(6)},**{"Bottle"+str(i):167 for i in range(7)}).items()},
    "skywhale":{"Starmaker":27124,"Starmaker/StarmakerLo":5100},
    "windtheatre":dict(IslandScreen=2036,Cumulus0=230,Cumulus1=210,Cumulus2=214,Wavetop0=261,Wavetop1=239,Wavetop2=235,Whitepoint=863,
                       Cloudmill=687,Turnstile=540,BellTender=1592,StarPennant=178,ToyPuff=110,ReefGull=153,PocketGirl=1536,PocketCat=902,PawFare=493,WindowHook=401),
    "magiclantern":dict(PepperCart=3197,WonderShow=3571,TideCog24=530,TideCog16=489,TideCog17=519,Turnkey=470,Minute=234,ClockPeg=179),
    "seltzer":dict(FizzSign=696,Spritz=5990,SpritzWorks=3540,GaugeSleeve=450,MeterClip=189,FizzValve=350,DraftCap=209,NewFlavour=201),
    "lemon":dict(Lemonbasket=878,Tumbler=710,TonicFill=338,Rind=274,Bendy=318,Lisbon=610,Fizz=97),
    "flowerboat":dict(HoneyPunt=2660,FlowerStand=1011,TwoLemons=369,OneLemon=280,FlowerBoat0=428,FlowerBoat1=426,FlowerBoat2=378,Candle=189),
    "pressure":dict(FizzyBottle=984,CrownLid=420,PressDais=1735,PumpArm=752,PressStem=358,PressNeedle=214),
    "oldcoach":{**dict(CoachCase=1500,CoachLid=670,CoachTown=780,CoachHill=474,CoachCloud=390,
                   CoachMill=208,CoachSteam=80,CoachPetal=52,CoachBed=2562,CoachLamp=162,CoachStar=284,
                   CoachWheel=212,CoachKey=382,CoachEngine=1071,CoachHut=320,CoachBlind=42,CoachFlour=220),
                   **{piece+tag+suffix:cost for tag in ("Lin","Gu","Lan","Tao","Man")
                      for piece,suffix,cost in (("Charm","",401),("Visage","",963),("Palm","R",105),("Palm","L",105))}},
    "milkround":{**{n+"/"+n+"Lo":k for n,k in dict(RoadFrame=1060,RoadFork=422,RoadFront=504,RoadRear=441,RoadCrank=208,RoadPedal=86).items()},**dict(RoadFrame=2790,RoadFork=1010,RoadRear=1120,RoadFront=1110,RoadCrank=570,
                     LoafKit=1120,LoafPleat=357,LoafLatch=312,LoafAuricleA=190,LoafAuricleB=190,LoafJoy=119,LoafGaze=117,
                     LoafTicket=284,LoafPaw=236,LoafChime=371,RoadPedal=189,LoafBag1=480,LoafBag2=480,BushelSeal=146,MorningDrop=721,MilkFlag=353)},
    "dining":dict(DiningCar=4530,DiningSeat0=346,DiningSeat1=346,DiningAwning=2210,DinnerFlag=218,
                  DiningStop=340,DiningSignal=110,Crease=180,SampleSlip1=201,SampleSlip2=201,PastryTender=591,ServingSlide=307),
    "kite":dict(Bogie=341,Mailwheel=341),
    "railway":dict(Weighpost=766,Yoke=710,Suspended=810,Semaphore=811,Ready=332,Waiting=327,Tunnel=1812,Engine=3810,Trainwheel=610,Freight0=710,Freight1=600,Freight2=600,
                   Freight3=710,Freight4=710,Tariff=395,Fullcoin=330,Halfcoin=300,Modelrail=940)
}


def pocket_windows(part):
    """Hexagonal glass in the tiny lamp. Retain one stable ID per seat."""
    p,n,c,mat,uv,bones,_ = part
    rings = []
    for x in sorted(np.unique(uv[:,0])):
        outer = np.flatnonzero((uv[:,0]==x) & (uv[:,1]==0))[:12]
        assert len(outer)==12
        rings.append(outer[::2])
    assert len(rings)==100
    ix = np.concatenate(rings)
    p = p[ix].reshape(100,6,3)
    normal = n[ix].reshape(100,6,3).mean(axis=1,keepdims=True)
    centre = p.mean(axis=1,keepdims=True)
    p = centre + (p-centre)*1.27 + .025*normal
    tri = np.array([0,1,2,0,2,3,0,3,4,0,4,5],np.uint32)
    faces = tri[None,:]+6*np.arange(100,dtype=np.uint32)[:,None]
    return p.reshape(-1,3),n[ix],c[ix],mat[ix],uv[ix],bones[ix],faces.flatten()


def preserve_rigging(opt,part,budget):
    """Keep both staffs attached. At phone size a long narrow pole is
    easy to prune, leaving the little red pennant floating in midair."""
    xyz=part[0]
    x,y,z=xyz.T
    faces=part[-1].reshape(-1,3)
    if part[3][0,0]==MATERIAL["Cloth"]:return part
    tall=(abs(x-.26)<.06)&(abs(z)<.06)&(y>=3.58)&(y<=5.23)
    low=(abs(x-3.14)<.06)&(abs(z)<.06)&(y>=1.45)&(y<=2.31)
    keep=(tall|low)[faces].all(1)&(np.ptp(y[faces],axis=1)>.69)
    # Stays follow the two quadratic arcs from art/landmarks.py and
    # art/props.py::rope. Keep each attached to the pennants it supports.
    for start,height,sag in ((3.10,2.23,.41),(-3.46,1.52,.62)):
        t=(x-start)/(.26-start)
        arc=height+(4.99-height)*t-sag*4*t*(1-t)
        stay=(t>-.012)&(t<1.012)&(abs(y-arc)<.061)&(abs(z)<.034)
        keep |= stay[faces].all(1)
    if not keep.any():return opt.reduce(part,budget)
    reduced=opt.reduce((*part[:-1],faces[~keep].ravel()),budget)
    return (*part[:-1],np.concatenate((reduced[-1],faces[keep].ravel())))


def preserve_trims(opt,part,budget):
    """Retain the round dormer lights, mullions and hand-carved shop sign."""
    p=part[0]
    mat=int(part[3][0,0])
    # A small pane is a single polygon. Reducing a group of separate panes
    # can turn one into a triangle while leaving the outline intact.
    if mat in (MATERIAL["Glass"],MATERIAL["Glow"]):return part
    x,y,z=p.T
    light=(abs(x-2.59)<.54)&(abs(y-4.31)<.54)&(abs(z-3.14)<.21)
    sign=(abs(x-2.59)<1.75)&(abs(y-3.12)<.386)&(abs(z-3.74)<.256)
    ids=part[-1].reshape(-1,3)
    keep=(light|sign)[ids].all(1)&(mat!=MATERIAL["Leaves"])
    if not keep.any():return opt.reduce(part,budget)
    bare=(*part[:-1],ids[~keep].ravel())
    weight=max(12,int(budget*(1-keep.mean())))
    rest=opt.reduce(bare,weight)
    return (*part[:-1],np.concatenate((rest[-1],ids[keep].ravel())))


def awning_panels(part,budget):
    """Sample the canvas grid exported by art/village.py::awning.

    The hem is sewn to the curved panel. Each surface has an independent
    reverse with the opposite normals. A permissive collapse across these
    seams used to light fragments of one side through the other.
    """
    pos,normal=part[:2]
    assert len(pos)==13*18*9
    fine=budget>900
    cols=(0,2,4,6,8) if fine else (0,3,5,8)
    body=(0,1,2,3,4,5) if fine else (0,2,4,5)
    hem=(0,1,2) if fine else (0,2)
    faces=[]
    for start in range(0,len(pos),18*9):
        for offset,rows,skip in ((0,body,54),(108,hem,27)):
            for i,j in zip(rows,rows[1:]):
                for x,y in zip(cols,cols[1:]):
                    a,b=start+offset+i*9,start+offset+j*9
                    for tri in ((a+x,a+y,b+y),(a+x,b+y,b+x)):
                        faces.append(tri)
                        faces.append(tuple(k+skip for k in reversed(tri)))
    ids=np.asarray(faces,dtype=np.uint32)
    a,b,c=pos[ids].transpose(1,0,2)
    assert (np.sum(np.cross(b-a,c-a)*normal[ids].mean(axis=1),axis=1)>0).all()
    assert np.allclose(pos[ids[::2]],pos[ids[1::2,::-1]])
    return (*part[:-1],ids.ravel())


def bakery_inlay():
    """Revolve the two-tone frame on the Blender gable, at street scale.

    This keeps both concentric arcs round all the way to the top. Reducing
    the two interlocked hoops together used to scatter white triangles.
    """
    xyz,normal,colour,mat,idx=[],[],[],[],[]
    def point(p,tint,axis=(0.,0.,1.),metal=0):
        xyz.append(p)
        normal.append(axis)
        colour.append([*tint,255])
        mat.append(metal)
        return len(mat)-1
    def hoop(r,z,b,tint):
        return [point((2.59+r*x,4.31+r*y,z),tint,(b*x,b*y,np.sqrt(1-b*b)))
                for x,y in angles]
    angles=[(np.cos(a),np.sin(a)) for a in np.arange(22)*(2*np.pi/22)]
    jade=(36,125,118)
    milk=(255,241,206)
    for profile,tint in (
        ([(.489,3.097,.94),(.454,3.183,.38),(.372,3.183,-.38)],jade),
        ([(.372,3.183,-.24),(.353,3.176,-.36),(.346,3.119,-.98)],milk)
    ):
        last=hoop(*profile[0],tint)
        for row in profile[1:]:
            cur=hoop(*row,tint)
            for j in range(len(angles)):
                idx.extend([last[j-1],last[j],cur[j-1],cur[j-1],last[j],cur[j]])
            last=cur
    # Raised inlays occupy the same positions as the pins and wheat on
    # the full-resolution Blender sign. Keep crisp edges in motion.
    def foil(x,y,w,h,a,bevel=.0):
        c,s=np.cos(a),np.sin(a)
        tint=(252,221,151)
        points=[point((x+c*u-s*v,y+s*u+c*v,3.784),tint,metal=2)
                for u,v in ((w,0),(bevel,h),(-w,0),(-bevel,-h))]
        idx.extend([*points[:3],points[0],points[2],points[3]])
    for side in (-1,1):
        for y in (2.94,3.30):foil(2.59+side*1.49,y,.036,.036,0.)
        a=.46*side
        x,y=2.59+side*1.29,3.14
        foil(x,y,.014,.176,a)
        for k in range(5):
            d=.031*(1 if k%2 else -1)
            up=.05*k-.085
            foil(x+np.cos(a)*d-np.sin(a)*up,y+np.cos(a)*up+np.sin(a)*d,
                 .025,.058,a-18*d)
    size=len(mat)
    return (np.array(xyz,'f'),np.array(normal,'f'),np.array(colour,'f')/255,
            np.array(mat,'B')[:,None],np.zeros((size,2),'f'),np.zeros((size,3),'B'),
            np.array(idx,np.uint32))


def bakery_street(opt,part,budget):
    """Remove the 14 box placeholders from the distant Blender export."""
    x,y,z=part[0].T
    faces=part[-1].reshape(-1,3)
    boxes=((abs(x-2.59)<1.35)&(y>1.074)&(y<2.49)&(z>2.7)&(z<3.01))[faces].all(1)
    assert boxes.sum()==14*12
    faces=faces[~boxes]
    # Preserve the facade. Weight the circular window's highlights and
    # the wood above the counter with a separate target for the exterior.
    top=((abs(x-2.59)<.54)&(abs(y-4.31)<.54)&(abs(z-3.14)<.21))[faces].all(1)
    sign=((abs(x-2.59)<1.75)&(abs(y-3.12)<.386)&(abs(z-3.74)<.256))[faces].all(1)
    rgb=np.rint(part[2][faces[:,0],:3]*255).astype(np.uint32)
    tint=rgb@np.array([65536,256,1],np.uint32)
    pane=top&np.isin(tint,[0x244f5a,0xf8db9b])
    sign&=np.isin(tint,[0x226361,0x60372b,0xcd7744,0xeab458,0xf8db9b])
    outline=sign&np.isin(tint,[0x226361,0x60372b,0xcd7744])
    fixed=pane|outline
    assert pane.sum()==38 and outline.sum()==132
    def group(mask,n):
        return opt.reduce((*part[:-1],faces[mask].ravel()),n)
    fillet=bakery_inlay()
    rest=budget-int(fixed.sum())-len(fillet[-1])//3
    return opt.combine([group(fixed,0),fillet,group(~(top|sign),rest)])


def towards_lane(part,bits,offset,box):
    """Keep a draw prefix for cameras standing on the road.

    For any point within this box the triangle's signed view volume is
    bounded above by its value at one corner. Skip triangles only when the
    entire box sees the back, with padding for rasterization precision.
    """
    lo,hi=bounds(part[0])
    step=np.maximum((hi-lo)/((1<<bits)-1),1e-7)
    v=lo+step*np.rint((part[0]-lo)/step)+np.array(offset)
    t=part[-1].reshape(-1,3)
    a,b,c=v[t].transpose(1,0,2)
    area=np.cross(b-a,c-a)
    corner=np.where(area>0,box[1],box[0])
    toward=np.sum(area*(corner-a),axis=1)
    pad=np.linalg.norm(area,axis=1)*np.linalg.norm(corner-a,axis=1)*.018
    keep=toward>=-np.maximum(pad,8e-6)
    count=int(np.count_nonzero(keep)*3)
    assert 0<count<len(part[-1])
    return (*part[:-1],np.vstack((t[keep],t[~keep])).ravel()),count


def shop_window(part,bits,station):
    """Keep the entire original building, but sort the opening-shot faces first.

    The camera's eye is fixed in local shop coordinates. Only the film gate
    (portrait, landscape or safe rectangle) changes. Geometry completely behind
    the solid shop wall, or winding away from the camera, is never submitted
    in this particular shot. Other angles continue to draw the complete mesh.
    """
    lens=[2.59,1.683,3.841,.132,-.061,5.169]
    x,y,z,heading,tilt,distance=lens
    eye=np.array([x+np.sin(heading)*np.cos(tilt)*distance,
                  y+np.sin(tilt)*distance,z+np.cos(heading)*np.cos(tilt)*distance])
    vertex=part[0]
    lo,hi=bounds(vertex)
    step=np.maximum((hi-lo)/((1<<bits)-1),1e-7)
    world=lo+step*np.rint((vertex-lo)/step)
    triangles=part[-1].reshape(-1,3)
    corners=world[triangles]
    a,b,c=corners.transpose(1,0,2)
    area=np.cross(b-a,c-a)
    toward=np.sum(area*(eye-a),axis=1)
    # Allow a small grazing angle. Subpixel snapping on the GPU can still
    # reveal a sliver of a tile along its silhouette at narrow screen sizes.
    edge=np.linalg.norm(area,axis=1)*np.linalg.norm(eye-a,axis=1)*.04
    sway=(part[3].ravel()[triangles]==MATERIAL["Leaves"]).any(axis=1)
    # Interior occluder, set back behind the counter. Conservative padding
    # at both ends keeps the timber edges and all the flower boxes.
    depth=2.5
    xy=eye+(corners-eye)*(depth-eye[2])/(corners[:,:,2:3]-eye[2])
    hidden=((corners[:,:,2]<depth)&(xy[:,:,0]>-3.97)&(xy[:,:,0]<4.01)&
            (xy[:,:,1]>.21)&(xy[:,:,1]<4.258)).all(axis=1)
    front=((toward>=-np.maximum(edge,6e-5))|sway)&~hidden
    order=np.concatenate((triangles[front],triangles[~front])).ravel()
    station.update(lens=lens,count=int(np.count_nonzero(front)*3))
    assert 0<station["count"]<len(order)
    return (*part[:-1],order)


def clearance_order(part,gate,key):
    """Put the complete gateway or wheel axle last. The deck and ropes remain
    in view when a camera on the beach looks through the overhead sign."""
    faces=part[-1].reshape(-1,3)
    p=part[0][faces]
    # The tops of mooring posts and their rope loops are below one metre.
    # Gate timber, lamps, pennants and the two diagonal stays share the
    # inland end, with at least one vertex over the mooring line.
    if key.startswith("Jetty"):
        movable=(p[:,:,2].max(axis=1)<-5.9)&(p[:,:,1].max(axis=1)>1.01)
    else:
        # Only the two cylindrical journals reach east of the wall here.
        movable=(p[:,:,0].max(axis=1)>3.81)&(abs(p[:,:,2]+.02).max(axis=1)<.351)
    gate[key]=int(3*np.count_nonzero(~movable))
    assert 0 < gate[key] < len(part[-1])
    return (*part[:-1],np.concatenate((faces[~movable],faces[movable])).ravel())


def model(opt,src,key,amount,bits,stall=None,lane=None,gate=None):
    lib = glb(src)
    parts = []
    if lib.actor:
        for name, budget in amount.items():
            if name in lib.groups:
                for part in lib.group(name):
                    parts.append(opt.reduce(part,budget))
    else:
        group = list(lib.group(key))
        if src=="skywhale":
            for part in group:
                layer = int(part[3][0,0])
                if amount<6000 and layer==4:
                    parts.append(pocket_windows(part))
                    continue
                high = [4290,5498,1065,773,0,1290,1320,1360,1270,2853,326]
                low = [1230,860,172,143,0,354,212,321,263,770,92]
                tiny = [247,180,54,36,0,82,68,74,74,122,24]
                budget = (high if amount>=6000 else low if amount>=2400 else tiny)[layer]
                parts.append(opt.reduce(part,budget))
            return encode(opt.combine(parts),False,14)
        total = sum(len(m[-1]) for m in group)
        for part in group:
            budget = max(10,round(amount*len(part[-1])/total))
            if part[3][0,0] == MATERIAL['Canopy']:
                budget = 0  # crossed planes hold a painted alpha texture
            if key=="Awning" and src=="village" and part[3][0,0]==MATERIAL['Cloth']:
                parts.append(awning_panels(part,budget))
            elif key=="Bakery" and src=="distance":
                parts.append(bakery_street(opt,part,budget))
            elif key=="Ferry" and src=="landmarks":
                parts.append(preserve_rigging(opt,part,budget))
            elif key=="Bakery" and src=="village":
                parts.append(preserve_trims(opt,part,budget))
            else:parts.append(opt.reduce(part,budget))
    combined=opt.combine(parts)
    if gate is not None:combined=clearance_order(combined,gate,key+('Lo' if src=='distance' else ''))
    if stall is not None:combined=shop_window(combined,bits,stall)
    if lane is not None:
        offset=[2.59,0,.06] if key=="Cupboard" else [0,0,0]
        combined,lane[key]=towards_lane(combined,bits,offset,lane["bounds"])
    return encode(combined,lib.actor,bits)


def animation(poses):
    binary = bytearray()
    data = json.loads(poses.read_bytes())
    data["pins"] = json.loads((GAME/"assets/props/pins.field").read_text())
    motions = data.pop('motions')
    data["rigs"] = {name: glb(name).rig() for name in ACTORS}
    data["motion"] = {}
    for name,m in motions.items():
        values = np.array(m["poses"], np.int16)
        moving = np.max(abs(values[:,:,4:]),axis=(0,2))
        shift = np.where(moving>0)[0]
        rows = np.concatenate([values[:,:,:4].reshape(len(values),-1),
                               values[:,shift,4:].reshape(len(values),-1)],axis=1)
        data["motion"][name] = [len(values), m["duration"], m["stride"],shift.tolist()]
        binary.extend(delta16(rows))
    return data,binary


def compile_all(work):
    opt = Simplify(work / "libmeshopt.so")
    data,raw = animation(work / "poses.json")
    data["meshes"] = {}
    data["stall"] = {}
    data["gate"] = {}
    data["lane"] = {"bounds":[[-3,.45,9.25],[5,5.25,24]]}
    print("movement", len(raw), len(zlib.compress(raw,9)))
    for src, key, label, amount, bits in builds(work):
        assert label not in data["meshes"]
        station=data["stall"] if label=="BakeryMid" else None
        lane=data["lane"] if label in ("CupboardLo","BakeryLo") else None
        gate=data["gate"] if label in ("JettyLo","Jetty","Mill","MillLo") else None
        spec, buf = model(opt,src,key,amount,bits,station,lane,gate)
        data["meshes"][label] = spec
        raw.extend(buf)
        print(label, spec[0], spec[1]//3, len(buf),len(zlib.compress(buf,6)))
    (work/"sculpt.json").write_text(json.dumps(data, ensure_ascii=False, separators=(",",":")))
    (work/"sculpt.dat").write_bytes(raw)
    print("models",len(data["meshes"]),"raw",len(raw),"deflate",len(zlib.compress(raw,9)))


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("work",type=Path)
    compile_all(ap.parse_args().work.resolve())
