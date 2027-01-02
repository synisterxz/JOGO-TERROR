"""Original first-person meshes. Blender 4.3, millimetres, +Z toward player.

blender -b --factory-startup -t 2 -P tools/SculptLucas.py
or append -- Grip Token Lantern to choose which GLBs to build.
No external body libraries, photos, texture packs or add-ons required.
"""
from pathlib import Path
import math as m
import sys
import bpy
import bmesh
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree
from math import sin, cos, pi, tau

ROOT = Path(__file__).resolve().parents[1]
DEST = ROOT / "assets" / "models"
DEST.mkdir(parents=True, exist_ok=True)
ALL = ("Grip", "Token", "Lantern")
ONLY = sys.argv[sys.argv.index("--")+1:] if "--" in sys.argv else ALL
ONLY = ONLY or ALL
X, Y, Z = np.eye(3)
rng = np.random.default_rng(214)
V = np.array
def norm(x):
    return x / np.maximum(np.linalg.norm(x, axis=-1, keepdims=True), 1e-9)
def smooth(x):
    t = np.clip(x, 0., 1.)
    return t*t*(3.-2.*t)
def linear(x):
    return np.where(x<=.04045,x/12.92,((x+.055)/1.055)**2.4)
def B(verts):
    # glTF Y-up conversion
    return np.array(verts) @ V([[.001,0,0],[0,0,.001],[0,-.001,0]])
def godot(verts):
    return np.array(verts) @ V([[1000.,0,0],[0,0,-1000.],[0,1000.,0.]])
def xyz(mesh, name="co"):
    a = np.empty(len(mesh.vertices)*3, dtype=np.float32)
    mesh.vertices.foreach_get(name,a)
    return godot(a.reshape(-1,3)) * (.001 if name=="normal" else 1.)
def setco(verts,coords):
    verts.foreach_set("co", np.float32(B(coords)).ravel())
def paint(mesh,colors):
    attr = mesh.color_attributes.new(name='Pigment',type='FLOAT_COLOR',domain='POINT')
    mesh.color_attributes.active_color = attr
    rgba = np.ones((len(mesh.vertices),4),dtype=np.float32)
    rgba[:,:3] = linear(np.clip(np.array(colors)/255.,0.,1.))
    attr.data.foreach_set("color",rgba.ravel())
def segment(p,a,b):
    a,b = V(a),V(b)
    u = np.clip((p-a)@(b-a)/np.sum((b-a)**2),0.,1.)
    d = np.linalg.norm(p-(a+u[:,None]*(b-a)),axis=1)
    return d,u
def path_dist(p,pts):
    return np.minimum.reduce([segment(p,a,b)[0] for a,b in zip(pts,pts[1:])])
def frame(d,side):
    d=norm(d)
    if abs(norm(side) @ d)>.99:
        side = Y if abs(d[1])<.94 else X
    e = norm(side-d*(side@d))
    return e,np.cross(d,e)
def curve(points,steps=4):
    q = np.asarray(points,float)
    fit = []
    for i in range(len(q)-1):
        a,b,c,d = q[[max(i-1,0),i,i+1,min(i+2,len(q)-1)]]
        for j in range(steps):
            t = j/steps
            fit.append(b+t*.5*((c-a)+t*((2*a-5*b+4*c-d)+t*(3*b-a-3*c+d))))
    return V(fit+[q[-1]])
class Form:
    def __init__(self, color=(255,255,255)):
        self.points,self.faces,self.colors = [],[],[]
        self.color = color
    def rows(self,rows,color=None,closed=True,cap=True):
        start = len(self.points)
        n=len(rows[0])
        for j,row in enumerate(rows):
            self.points.extend(row)
            k = start+j*n
            if callable(color):
                self.colors.extend(color(j,i) for i in range(n))
            else:
                self.colors.extend([self.color if color is None else color]*n)
            if not j:
                continue
            for i in range(n if closed else n-1):
                a,b=k+i,k+(i+1)%n
                self.faces.append((a-n,b-n,b,a))
        if cap:
            self.faces.append(tuple(range(start+n-1,start-1,-1)))
            self.faces.append(tuple(range(k,k+n)))
    def bead(self,p,size,color=None,axis=Z,up=X,n=16,r=12):
        axis=norm(axis)
        a,b=frame(axis,up)
        rx,ry,rz=size
        self.rows([[V(p)+rz*sin(t)*axis+cos(t)*(rx*cos(v)*a+ry*sin(v)*b)
                    for v in np.arange(n)*(tau/n)] for t in np.linspace(-1.559,1.559,r)],color)
    def tube(self,coords,radii,side=X,n=18,color=None,steps=3,ends=True):
        if np.isscalar(radii):
            radii=[radii]*len(coords)
        if np.isscalar(radii[0]):
            radii=[(r,r) for r in radii]
        spline=curve([tuple(p)+tuple(r) for p,r in zip(coords,radii)],steps)
        samples=spline[:,:3]
        out=[]
        for i,c in enumerate(samples):
            d=norm(samples[min(i+1,len(samples)-1)]-samples[max(i-1,0)])
            side,v=frame(d,side)
            a,b=spline[i,3:]
            out.append([c+a*cos(phi)*side+b*sin(phi)*v for phi in np.arange(n)*(tau/n)])
        self.rows(out,color)
        if ends:
            for i in [0,-1]:
                a,b=spline[i,3:]
                self.bead(samples[i],(a,b,min(a,b)),color,
                          norm(samples[1]-samples[0] if i==0 else samples[-1]-samples[-2]),
                          X if i==0 else side,16,9)
    def emit(self,name,with_color=True):
        mesh=bpy.data.meshes.new(name)
        mesh.from_pydata(B(self.points).tolist(),[],self.faces)
        bm=bmesh.new()
        bm.from_mesh(mesh)
        bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:])
        bm.to_mesh(mesh)
        bm.free()
        mesh.update()
        for tri in mesh.polygons:tri.use_smooth=True
        obj=bpy.data.objects.new(name,mesh)
        bpy.context.collection.objects.link(obj)
        if with_color:paint(mesh,self.colors)
        return obj

class Hand:
    def __init__(self,name):
        self.name=name
        self.flesh=Form()
        self.plate=Form()
        self.nails=[]
        self.flex=[]
        self.veins=[]
        self.tendons=[]
        self.scores=[]
        self.parts=[]
        self.bases=[]
        self.knuckles=[]
        self.folds=[]
        self.hairs=Form()
        self.pinches=[]
    def bone(self,a,b,thickness,side,axes):
        self.flesh.tube([a,b],[(thickness,axes[0]),(thickness*.91,axes[1])],side)
    def digit(self,points,radii,tip_normal,aspect=1.,thumb=False,animated=(0,0,0)):
        # Profile sampled at metacarpal, two interphalangeal joints and pad.
        a,b,c,d=V(points,dtype=float)
        x,y,z,t=radii
        path=[a,.59*a+.41*b,b,.52*b+.48*c,c,.58*c+.42*d,d]
        rr=[x,.49*(x+y)*.946,y,(y+z)*.463,z,.487*(z+t),t]
        w=norm(d-c)
        lift,across=frame(w,V(tip_normal,dtype=float))
        side=across.copy()
        for direction in (c-b,b-a):
            side=frame(norm(direction),side)[0]
        self.flesh.tube(path,[(r*aspect,r) for r in rr],side,n=24,steps=3,ends=False)
        self.flesh.bead(a,(x*aspect,x,x),axis=norm(b-a),up=side)
        self.flesh.bead(d-w*.27-lift*.5,(t*aspect,t*1.015,t*.95),axis=w,up=across,n=22)
        self.flesh.bead(d-w*t*.51-lift*t*.24,(t*.96*aspect,t*.833,t*1.185),axis=w,up=across,n=18)
        self.bases.append((a,b,c,d))
        self.knuckles.extend([(a,x),(b,y),(c,z),(d,t)])
        self.folds.extend([(b,norm(c-a),y),(c,norm(d-b),z)])
        self.nails.append((d,w,across,lift,t,thumb))
        self.pinches.append((V(animated),d,w,across))
        if np.linalg.norm(animated)>0:self.flex.append((a,b,c,d,V(animated),x))
    def wrist(self,base,axis,lateral,width):
        self.axis=norm(V(axis))
        self.side,self.top=frame(self.axis,lateral)
        self.base=V(base)
        self.width=width
        p,d=self.base,self.axis
        self.flesh.bead(p-d*6,(width-.48,21.41,32.),axis=d,up=self.side)
        self.flesh.tube([p-d*37,p-d*13,p+d*6,p+d*27,p+d*56,p+d*81],
                [(width*.61,13),(width-2.8,20.1),(width+.56,20.85),(width-.24,21.7),
                 (width+1,23),(width+2,26)],self.side,32,steps=3,ends=False)
        for k in [-1.,1.]:
            self.flesh.bead(p+d*6+k*self.side*width*.79,(8,12,14),axis=d,up=self.side)
    def grip(self):
        self.wrist((35,-81,104),(.43,-.29,.86),Y,32)
        f=self.flesh
        f.tube([(36,-77,94),(37,-76,77),(39,-73,58),(38,-72,38),(36,-70,24)],
               [(34,19),(39,21),(41,18),(39,16),(30,14)],Y,30,steps=4,ends=False)
        f.bead((14,-64,83),(28,22,32),axis=Y,up=X,n=24)
        f.bead((26,-98,77),(23,17,23),axis=Z,up=Y)
        f.bead((31,-46,61),(22,15,27),axis=Z,up=X)
        for j in range(3):
            h=-69-j*19.5
            z=j*5.
            base=(39-j*2,h,29+z)
            self.digit([base,(28,h-.8,-5+z),(-2,h+1,-11+z),(-22,h+5,-1+z)],
                [(11.7,10.35,9.9,9.1),(11.,9.7,9.2,8.3),(9.9,8.9,8.3,7.4)][j],
                (-1.,0.,-.6),1.02)
        self.digit([(41,-47,32),(35,-44,-6),(22,-46,-34),(2,-46,-39)],
                   (12.4,10.1,9.4,8.65),(0,0,-1),1.,False,(0,-1,6.9))
        self.digit([(5,-64,83),(-16,-47,69),(-27,-39,45),(-31,-37,21)],
                   (18.1,14.2,11.95,10.6),(-1,.18,0),1.092,True)
        self.veins=[[(42,-63,133),(51,-68,105),(48,-73,84),(54,-70,62),(53,-76,48),(50,-69,32)],
                    [(48,-73,84),(51,-84,76),(53,-93,61),(51,-96,46)],
                    [(37,-52,110),(31,-46,92),(21,-37,82),(15,-40,66)]]
        self.scores=[[(7,-44,92),(0,-48,90),(-6,-49,86)],[(53,-70,44),(54,-64,51),(55,-62,60)]]
        for j in range(3):
            self.tendons.append([(50,-71-j*7,97),(55-j*1.6,-54-j*20,63),(53-j,-48-j*20,31)])
    def token(self):
        self.wrist((-67,-111,23),(-.29,-.84,.46),X,31)
        f=self.flesh
        f.tube([(-66,-104,19),(-64,-89,12),(-60,-66,4),(-58,-51,-4),(-56,-41,-11)],
               [(29,20),(35,19.3),(39,18.5),(40,17),(34,14)],X,34,steps=4,ends=False)
        f.bead((-43,-65,15),(22,13,30),axis=Y,up=X)
        f.bead((-49,-71,12),(24,14,30),axis=Y,up=X)
        f.tube([(-48,-79,14),(-35,-65,17),(-31,-57,20),(-19,-45,24)],[(15,11),(17,12),(15,13),(11,11)],X)
        f.bead((-61,-87,11),(31,17,27),axis=Y,up=X)
        f.bead((-81,-67,1),(14,15,29),axis=Y,up=X)
        self.digit([(-39,-32,-10),(-30,-1,-18),(-15,10,-15),(0,8,-11.5)],
                   (12,10.3,9.12,8.75),(0,.55,-1),1.,False,(3,17,-6))
        self.digit([(-60,-33,-10),(-55,-10,-39),(-30,-15,-49),(-20,-33,-38)],
                   (11.8,10.3,9.3,8.5),(1.,0,-.6))
        self.digit([(-79,-41,-11),(-73,-20,-36),(-52,-27,-54),(-42,-45,-44)],
                   (11.4,9.8,9.,8.4),(1.,0,-.6))
        self.digit([(-92,-55,-8),(-91,-37,-30),(-77,-42,-46),(-65,-57,-41)],
                   (9.9,8.7,8.,7.2),(.85,0,-.46))
        self.digit([(-42,-65,12),(-20,-45,23),(-10,-28,18),(-6,-11.3,13.95)],
                   (16.8,13.6,11.7,10.7),(.34,.05,1.),1.086,True,(23,-10,6))
        self.veins=[[(-72,-125,54),(-69,-103,42),(-66,-80,27),(-67,-64,20),(-60,-47,14),(-60,-37,6)],
                    [(-67,-64,21),(-77,-57,16),(-79,-43,6)],
                    [(-46,-107,41),(-49,-94,31),(-47,-76,27),(-51,-70,26),(-50,-51,23),(-46,-45,14)],
                    [(-47,-76,27),(-58,-70,22),(-67,-64,21)]]
        self.scores=[[(-70,-58,17),(-61,-54,18),(-54,-51,17)], [(-30,-13,-6),(-32,-17,-6),(-34,-18,-6)]]
        for j in range(4):
            self.tendons.append([(-52-11*j,-94,28),(-47-14*j,-69,21),(-41-17*j,-39-j*3,7)])
    def lantern(self):
        self.wrist((54,-41,59),(.45,-.47,.78),norm(X-Y),32)
        f=self.flesh
        f.tube([(48,-36,52),(39,-22,39),(32,-13,22),(32,-8,1),(35,-6,-24)],
               [(31,21),(36,21),(39,17.3),(37,16.5),(25,14)],Z,34,steps=4,ends=False)
        f.bead((24,-6,40),(24,15,25),axis=Y,up=X)
        f.bead((42,-26,45),(24,19,29),axis=Z,up=norm(X-Y))
        f.bead((25,6,21),(17,18,29),axis=Z,up=X)
        for i in range(4):
            z=-32+20*i
            d=i*.9
            self.digit([(31,-17,z),(9,-31-.56*i,z-1),(-16+d,-26-.67*i,z-1.3),(-26.9+d,-5-d*2.7,z)],
                       [(11.6,10.5,9.5,8.8),(11.55,10.35,9.8,9.3),
                        (11.,9.7,8.89,8.24),(9.96,8.8,8.,7.7)][i],
                       (-1.,-.46,-.2),1.)
        self.digit([(25,8,26),(14,24,7),(6,28,-18),(-2,27,-37)],
                   (16.7,13.8,11.6,10.35),(-.32,1.,-.14),1.113,True,(-1.2,-3.3,-2.1))
        self.veins=[[(36,19,26),(40,15,17),(46,12,10),(45,9,-8),(46,3,-17)],
                    [(46,12,10),(49,4,20),(49,1,29),(55,-12,42),(59,-23,64)],
                    [(19,17,41),(28,12,43),(39,5,45),(47,0,44)]]
        self.scores=[[(34,12,35),(39,7,39),(44,2,37)],[(3,38,-24),(-.4,37,-27)]]
        for j in range(3):
            self.tendons.append([(58,-24,63),(54,-12,27-j*8),(45,-13,-20+j*15)])

    def sculpt(self):
        # Convert the intersecting anatomical masses to one manifold skin.
        obj = self.flesh.emit("Dermis",False)
        bpy.context.view_layer.objects.active=obj
        obj.select_set(True)
        mesh=obj.data
        mesh.remesh_voxel_size=.001025
        mesh.remesh_voxel_adaptivity=0.
        mesh.use_remesh_preserve_volume=False
        bpy.ops.object.voxel_remesh()
        s=obj.modifiers.new("Pad between tendons","SMOOTH")
        s.factor=.76
        s.iterations=14
        bpy.ops.object.modifier_apply(modifier=s.name)
        p,n=xyz(mesh),xyz(mesh,"normal")
        x,y,z=p.T
        broad=np.sin(x*.18+np.cos(z*.23)+y*.06)+np.cos(x*.26+y*.14+z*.041)+np.sin(z*.072-y*.03)
        veins=np.zeros(len(p))
        scuff=np.zeros(len(p))
        joint=np.zeros(len(p))
        bone=np.zeros(len(p))
        dirt=np.zeros(len(p))
        folds=np.zeros(len(p))
        cuts=np.zeros(len(p))
        wet=np.zeros(len(p))
        stretch=np.zeros(len(p))
        toe=np.zeros(len(p))
        shift=np.zeros(len(p))
        for pts in self.tendons:
            d=path_dist(p,curve(pts,4))
            bone=np.maximum(bone,np.exp(-(d/5.7)**2))
        # Painted blood vessels are recessed beneath a slightly raised dermal layer.
        for pts in self.veins:
            d=path_dist(p,curve(pts,3))
            veins=np.maximum(veins,np.exp(-(d/2.17)**2))
            wet=np.maximum(wet,np.exp(-(d/4.86)**2))
        for pts in self.scores:
            d=path_dist(p,curve(pts,3))
            cuts=np.maximum(cuts,np.exp(-(d/1.39)**2))
            scuff=np.maximum(scuff,np.exp(-(d/3.)**2))
        for pos,radius in self.knuckles:
            d=np.linalg.norm(p-pos,axis=1)
            joint=np.maximum(joint,np.exp(-(d/(radius*1.23))**2))
        for pos,along,r in self.folds:
            vec=p-pos
            t=vec@along
            local=np.exp(-(np.linalg.norm(vec,axis=1)/(1.46*r))**4)
            creases=.51+.48*np.cos(2.73*t-m.cos(r*6.1)+broad*.75)
            folds+=local*np.exp(-(t/(r*.64))**2)*creases**2
            stretch+=local*(.42+.58*np.cos(t*.62))
        for d,w,a,l,r,_ in self.nails:
            rel=p-d
            u,v,h=(rel@a)/r,(rel@w)/r,(rel@l)/r
            uv=np.sqrt(u*u*1.57+((v+.119)*1.3)**2)
            top=smooth((h-.27)/.44)
            toe=np.maximum(toe,top*np.exp(-(uv/1.32)**2))
            ring=np.exp(-((uv-1.09)/.155)**2)*top
            dirt=np.maximum(dirt,ring)
            shift+=.41*ring-.38*smooth((1.14-uv)/.45)*top
        wrist=(p-self.base)@self.axis
        folds+=.63*(.5+.5*np.sin(wrist*1.66+.59*broad))**5 * np.exp(-((wrist-13.)/10.25)**2)
        # Tiny, deterministic height variation. Fine pores are evaluated in the fragment shader.
        d=shift+.56*veins+.17*wet+.61*bone-.4*folds+.22*stretch-.24*cuts+.045*broad
        displacement=n*d[:,None]
        p+=displacement
        setco(mesh.vertices,p)
        mesh.update()
        # Decimate in model space once, preserving the knuckle silhouettes.
        dec=obj.modifiers.new("Silhouette","DECIMATE")
        dec.ratio=min(1.,19950./len(p))
        dec.use_collapse_triangulate=True
        bpy.ops.object.modifier_apply(modifier=dec.name)
        mesh=obj.data
        for tri in mesh.polygons:tri.use_smooth=True
        p2,n2=xyz(mesh),xyz(mesh,"normal")
        # Project the annotated high-res sculpt onto the final surface.
        from mathutils.kdtree import KDTree
        kd=KDTree(len(p))
        for i,v in enumerate(p):kd.insert(v,i)
        kd.balance()
        near=np.array([kd.find(v)[1] for v in p2])
        x,y,z=p2.T
        # Soft ambient occlusion from the folded fingers only, independent of scene lighting.
        tree=BVHTree.FromPolygons(p2.tolist(),[tuple(poly.vertices) for poly in mesh.polygons])
        ao=np.zeros(len(p2))
        for i,(origin,no) in enumerate(zip(p2,n2)):
            e,t=frame(no,X)
            start=Vector(origin+no*.28)
            for j in range(10):
                ang=j*2.39996
                a=.28+.072*j
                v=Vector(no*a+m.sqrt(1.-a*a)*(e*cos(ang)+t*sin(ang)))
                _,_,_,dist=tree.ray_cast(start,v,26.)
                if dist is not None:ao[i]+=.1*(1.-dist/26.)
        skin=V([190.,137.,108.])+broad[near,None]*V([3.8,3.5,3.4])
        skin+=joint[near,None]*V([12.,-5.,-3.])
        skin+=bone[near,None]*V([10.,9.,8.])
        skin+=wet[near,None]*V([-14.,-4.,2.])+veins[near,None]*V([-15.,-3.,6.])
        skin+=stretch[near,None]*V([6.,-5.,-2.])-folds[near,None]*V([16.,21.,18.])
        skin-=dirt[near,None]*V([38.,43.,28.])
        skin+=scuff[near,None]*V([5.,-27.,-22.])+cuts[near,None]*V([14.,-36.,-21.])
        skin+=toe[near,None]*V([12.,-1.,7.])
        # Distinct pigment on points of contact, nails and the two wrist bones.
        speckle=(np.sin(x*.93-y*.5)+np.sin(z*1.48+x*1.09)+np.sin(y*1.855+x*3.01-z*1.6))
        skin+=speckle[:,None]*V([2.1,1.8,1.3])
        skin-=smooth((speckle-1.7)/.99)[:,None]*V([10,13,9])
        skin+=np.sin(x+y*1.77-z*2.72)[:,None]*V([2.,2.,2.])
        skin*=1.-.51*ao[:,None]**.88
        paint(mesh,skin)
        self.animate(obj,p2)
        self.parts.append(obj)
        self.fingernails()
        self.forearm_hair(p2,n2,ao)
    def animate(self,obj,p):
        obj.shape_key_add(name="Basis",from_mix=False)
        obj.data.shape_keys.use_relative=True
        key=obj.shape_key_add(name="Flex",from_mix=False)
        new=p.copy()
        all_d=[path_dist(p,k) for k in self.bases]
        for a,b,c,d,mv,r in self.flex:
            dist=path_dist(p,[a,b,c,d])
            locality=1.-smooth((dist-1.16*r)/(.52*r))
            proximity=np.minimum.reduce(all_d)
            locality*=1.-smooth((dist-proximity-.65)/5.2)
            u=np.clip((p-a)@norm(b-a)/np.linalg.norm(b-a),0,1)
            z=np.clip((p-b)@norm(d-b)/np.linalg.norm(d-b),0,1)
            flex=smooth(np.maximum(u*.46,.46*np.clip(u*5.,0,1)+.54*z))
            new+=mv*(flex*locality)[:,None]
        setco(key.data,new)
        obj.data.update()
    def fingernails(self):
        # Separate translucent keratin beds, pale lunulae, darker lateral gutters.
        nail=Form()
        for d,w,a,l,r,big in self.nails:
            rows=[]
            for j in range(15):
                q=j/14.
                row=[]
                for i in range(15):
                    f=i/7.-1.
                    end= .651-.154*f*f-.086*f**6
                    begin=-.97+.23*f*f+.16*f**6
                    v=(1-q)*begin+q*end
                    height=1.059-.221*f*f-.069*q-.169*max(0,v*1.36)**2-.056*max(0,-v)**2
                    row.append(d+r*(v*w+f*(.699 if big else .662)*(1.-.111*q)*a+height*l))
                rows.append(row)
            def shade(j,i):
                x=abs(i/7.-1.)
                c=V([195,132,113.])+V([11,12,13])*(1-x)
                c+=V([12.,21.,21.])*(j<3 and x<.698)
                if j>11:c=V([216.,194.,165.])*(1.-x*.123)
                if j in [0,14] or i in [0,14]:c*=.66
                return c
            nail.rows(rows,shade,False,False)
        obj=nail.emit("Keratin")
        self.animate(obj,xyz(obj.data))
        self.parts.append(obj)
    def forearm_hair(self,p,n,ao):
        t=(p-self.base)@self.axis
        q=np.flatnonzero((t>-23)&(t<46)&(ao<.28))
        if not len(q):return
        strands=Form((68,44,34))
        for i in rng.choice(q,min(200,len(q)),replace=False):
            at=p[i]-.15*n[i]
            direction=norm(self.axis+self.side*rng.normal()*.45)
            length=rng.uniform(2.,6.)
            strands.tube([at,at+n[i]*.79+direction*(length*.45),at+direction*length+.74*n[i]],
                         [.074,.079,.013],self.side,4,steps=1,ends=False)
        self.parts.append(strands.emit("Down"))
    def sleeve(self):
        p,d,u,v=self.base,self.axis,self.side,self.top
        def coord(x,y,z):
            return p+u*x+v*y+d*z
        def ring(z,rx,ry,amp,extra=0.):
            def point(t):
                fold=amp*(.46*m.cos(6.*t+z*.074)+.24*sin(3.*t-z*.24)+.33*sin(9*t-z*.091)+.18*sin(15*t))
                return coord((rx+fold)*cos(t),(ry+fold)*sin(t),z+extra*sin(3*t+.33))
            return [point(t) for t in np.arange(72)*(tau/72.)]
        # Two rows of saddle stitching on an oxblood cuff under a canvas coat.
        lining=Form((68,43,30))
        lining.rows([ring(t,*s) for t,*s in [(44,29,23.,.3),(40,35,26.6,.38),(41,36.4,27.9,.2),
                                              (45,37,28,.28),(51,36.,27.5,.33),(68,39,30,.81),(83,41,33,.8)]],
                    cap=False)
        self.parts.append(lining.emit("Cuff"))
        coat=Form((57,69,68))
        profile=[(62,36,29,1.6),(60,42,35,1.78),(62,45,37,2.3),(67,46,38,2.7),
                 (70,44,36,1.93),(75,46,38,3),(79,45,38,3.6),(88,48,40,5.2),(97,45,40,6.2),
                 (110,53,43,6.7),(121,56,43,6.3),(132,50,40,7.6),(151,58,52,11.8),
                 (160,61,49,5.7),(177,58,49,8.3),(210,65,55,10.),(310,76,70,12.)]
        rows=[ring(*s,2.1 if i<7 else 8.) for i,s in enumerate(profile)]
        coat.rows(rows,lambda j,i: V([55.,68.,67.])*(.69 if j in [0,1,4,8,11] else 1.+.041*cos(i*1.65+j)))
        self.parts.append(coat.emit("WaxCotton"))
        thread=Form((172,129,77))
        for row in [ring(46,37.2,28.2,.21),ring(66,46.2,38.1,2.6,2.1),ring(69,45,37.,2.1,2.1)]:
            for i,k in enumerate(row):
                thread.tube([k,k*.34+row[(i+1)%72]*.66],.33,n=5,steps=1,ends=False)
        self.parts.append(thread.emit("Thread"))
        brass=Form((196,156,91))
        theta = m.atan2(v@Z,u@Z)-.45
        away=norm(u*cos(theta)+v*sin(theta))
        at=coord(46*cos(theta),37*sin(theta),75)
        brass.bead(at,(6.7,6.7,2.4),axis=away,n=24)
        brass.bead(at+away*2,(4.2,4.2,.76),axis=away,color=(114,70,38))
        self.parts.append(brass.emit("Snap"))
    def make(self):
        bpy.ops.wm.read_factory_settings(use_empty=True)
        global rng
        rng=np.random.default_rng(214+ALL.index(self.name))
        getattr(self,self.name.lower())()
        self.sculpt()
        self.sleeve()
        for o in self.parts:
            print(o.name,len(o.data.vertices),len(o.data.polygons),flush=True)
            o.select_set(True)
        bpy.ops.export_scene.gltf(filepath=str(DEST/(self.name+".glb")),export_format="GLB",
            export_materials='NONE',export_yup=True,export_vertex_color='ACTIVE',
            export_active_vertex_color_when_no_material=True,export_morph=True,export_morph_normal=True,
            export_animations=False,export_apply=False,use_selection=True,export_normals=True)
for key in ONLY:
    if key not in ALL:raise ValueError(key)
    print("Modelling",key,flush=True)
    Hand(key).make()
