import random, math
import numpy as np, contourpy
SKY='#C5DDD6';SUN='#FFE39A';FAR='#8DB3AB';FARS='#7BA39B';SNOW='#F2F8F6';MID='#5B8C80';MIDS='#4D7D72';H1='#3A6E5C';H2='#255343';FG='#12342A';LAC='#8FC3C9';Y='#FFC61A'
def jag(p,r,amp,n=3):
    for _ in range(n):
        q=[p[0]]
        for a,b in zip(p,p[1:]):
            L=abs(b[0]-a[0]); q.append(((a[0]+b[0])/2+r.uniform(-.12,.12)*L,(a[1]+b[1])/2+r.uniform(-1,1)*amp)); q.append(b)
        p=q; amp*=.5
    return p
def P(pts,close=True): return 'M'+'L'.join(f'{x:.0f} {y:.0f}' for x,y in pts)+('Z' if close else '')
def mont(w,h,keys,seed,c,cs,snow=None,amp=7):
    """keys : creux et sommets alternés, en commençant par un creux"""
    r=random.Random(seed); segs=[jag([a,b],r,amp) for a,b in zip(keys,keys[1:])]
    ridge=[keys[0]]
    for s in segs: ridge+=s[1:]
    o=f'<path d="{P([(keys[0][0],h)]+ridge+[(keys[-1][0],h)])}" fill="{c}"></path>'
    om=''; ne=''
    for i in range(1,len(keys),2):
        if i>=len(keys)-1: break
        px,py=keys[i]; R=segs[i]; L=segs[i-1]; vx,vy=R[-1]
        back=jag([(px+(vx-px)*.12,h),(px,py)],r,9)
        om+=P(R+[(vx,h)]+back[:-1])
        if snow:
            d=py+snow; A=[q for q in L if q[1]<d]; B=[q for q in R if q[1]<d]
            x0,x1=A[0][0],B[-1][0]; n=5; z=[]
            for k in range(1,n*2): z.append((x1+(x0-x1)*k/(n*2),d+(-9 if k%2 else 7)+r.uniform(-3,3)))
            ne+=P(A+B[1:]+z)
    return o+f'<path d="{om}" fill="{cs}"></path>'+(f'<path d="{ne}" fill="{SNOW}"></path>' if snow else '')
def colline(w,h,pts,c):
    d=f'M{pts[0][0]} {pts[0][1]}'
    for i in range(len(pts)-1):
        a=pts[max(i-1,0)];b=pts[i];e=pts[i+1];f=pts[min(i+2,len(pts)-1)]
        d+=f' C{b[0]+(e[0]-a[0])/6:.0f} {b[1]+(e[1]-a[1])/6:.0f} {e[0]-(f[0]-b[0])/6:.0f} {e[1]-(f[1]-b[1])/6:.0f} {e[0]} {e[1]}'
    return f'<path d="{d}L{pts[-1][0]} {h}L{pts[0][0]} {h}Z" fill="{c}"></path>'
def ysur(pts,x):
    for a,b in zip(pts,pts[1:]):
        if a[0]<=x<=b[0]:
            t=(x-a[0])/(b[0]-a[0]); t=t*t*(3-2*t); return a[1]+(b[1]-a[1])*t
    return pts[-1][1]
def sapin(x,y,h):
    w=h*.42; k=[(0,0),(.17,.30),(.09,.30),(.31,.60),(.17,.60),(.5,.92),(.06,.92),(.06,1)]
    R=[(x+a*w,y-h+b*h) for a,b in k]; L=[(2*x-a,b) for a,b in reversed(R[1:])]
    f=(lambda v:f'{v:.0f}') if h>40 else (lambda v:f'{v:.1f}'.rstrip('0').rstrip('.'))
    return 'M'+'L'.join(f'{f(a)} {f(b)}' for a,b in R+L)+'Z'
def eclaircir(c,t):
    r,g,b=(int(c[k:k+2],16) for k in (1,3,5)); return '#%02X%02X%02X'%tuple(round(v+(255-v)*t) for v in (r,g,b))
def foret(pts,c,seed,pas,h0,h1,trous=()):
    """courbes de niveau sous le haut de la colline, à la place d'une rangée de sapins"""
    r=random.Random(seed); d=''; x0,x1=pts[0][0],pts[-1][0]; n=max(int((x1-x0)/14),4)
    for k in range(3):
        dy=h0*(.32+.42*k); ph=r.uniform(0,6.3); A=r.uniform(.8,2.2)
        q=[(x0+(x1-x0)*i/n,ysur(pts,x0+(x1-x0)*i/n)+dy+A*math.sin(ph+i*.9)) for i in range(n+1)]
        d+=lisse(q)
    w=1.6 if h0>20 else 1.1
    return f'<path d="{d}" fill="none" stroke="{eclaircir(c,.2)}" stroke-width="{w}" stroke-linecap="round"></path>'
def contours(w,h,seed,n=9,step=13):
    r=np.random.RandomState(seed); xs=np.arange(-20,w+21,step); ys=np.arange(-20,h+21,step)
    X,Y_=np.meshgrid(xs,ys); Z=np.zeros_like(X,float)
    for _ in range(7):
        cx,cy=r.uniform(0,w),r.uniform(0,h); s=r.uniform(55,120); Z+=r.uniform(.5,1)*np.exp(-((X-cx)**2+((Y_-cy)*1.2)**2)/(2*s*s))
    d=''
    for L in np.linspace(Z.min()+.12,Z.max()-.06,n):
        for p in contourpy.contour_generator(xs,ys,Z).lines(L):
            if len(p)<8: continue
            d+='M'+' '.join(f'{a:.0f},{b:.0f}' for a,b in p)
    return d
def sentier(pts,w0,w1,c=Y):
    """ruban qui s'affine avec la distance"""
    q=[]
    for i in range(len(pts)-1):
        a=pts[max(i-1,0)];b=pts[i];e=pts[i+1];f=pts[min(i+2,len(pts)-1)]
        for k in range(8):
            t=k/8; q.append(tuple(.5*(2*b[j]+(e[j]-a[j])*t+(2*a[j]-5*b[j]+4*e[j]-f[j])*t*t+(3*b[j]-a[j]-3*e[j]+f[j])*t**3) for j in (0,1)))
    q.append(pts[-1]); n=len(q); A=[];B=[]
    for i,(x,y) in enumerate(q):
        x0,y0=q[max(i-1,0)];x1,y1=q[min(i+1,n-1)]; L=math.hypot(x1-x0,y1-y0) or 1
        w=(w0+(w1-w0)*i/(n-1))/2; nx,ny=-(y1-y0)/L*w,(x1-x0)/L*w
        A.append((x+nx,y+ny));B.append((x-nx,y-ny))
    return '<path d="M'+'L'.join(f'{x:.1f} {y:.1f}' for x,y in A+B[::-1])+f'Z" fill="{c}"></path>'
def svg(w,h,inner,style=''): return f'<svg aria-hidden="true" width="{w}" height="{h}" viewBox="0 0 {w} {h}" style="display: block; {style}">{inner}</svg>'
def bande(w,h,seed,fond=True,sol=FG,dec=0):
    """bandeau : sommets, forêt, sol foncé en bas"""
    b=h
    k=[(-20,b-52),(44,b-104),(96,b-64),(150,b-122),(214,b-60),(268,b-96),(318,b-58),(372,b-112),(420,b-60)]
    k=[(x+dec if 0<x<390 else x,y) for x,y in k]
    c1=[(0,b-44),(90,b-58),(200,b-38),(300,b-54),(390,b-40)]; c2=[(0,b-22),(110,b-14),(230,b-28),(390,b-12)]
    return (f'<rect width="{w}" height="{h}" fill="{SKY}"></rect>' if fond else '')+mont(w,h,k,seed,FAR,FARS,20,5)+colline(w,h,c1,H1)+foret(c1,H1,seed+1,13,18,30)+colline(w,h,c2,sol)+foret(c2,sol,seed+2,17,26,46)
def accueil():
    w,h=390,860
    k1=[(-30,470),(38,372),(96,430),(196,290),(292,426),(344,360),(430,460)]
    k2=[(-30,520),(90,438),(170,498),(300,424),(430,520)]
    c1=[(0,520),(80,500),(190,532),(300,506),(390,528)]; c2=[(0,600),(120,566),(250,604),(390,570)]; c3=[(0,690),(100,664),(230,700),(390,668)]
    s=f'<rect width="{w}" height="{h}" fill="{SKY}"></rect><circle cx="300" cy="330" r="44" fill="{SUN}"></circle>'
    s+=mont(w,h,k1,5,FAR,FARS,46,9)+mont(w,h,k2,9,MID,MIDS,None,8)
    s+=colline(w,h,c1,H1)+foret(c1,H1,3,15,24,40,((150,215),))
    s+=sentier([(138,584),(166,564),(220,551),(232,538),(198,526),(184,514)],7,2)
    s+=colline(w,h,c2,H2)+foret(c2,H2,4,21,38,66,((120,262),))
    s+=sentier([(150,740),(250,704),(262,670),(176,648),(112,626),(114,600),(140,564)],20,7)
    s+=colline(w,h,c3,FG)+foret(c3,FG,8,30,70,128,((92,300),))
    return svg(w,h,s,'position: absolute; inset: 0')
MINI={'balade':lambda:colline(112,84,[(0,52),(56,44),(112,54)],H1)+foret([(0,52),(56,44),(112,54)],H1,2,11,16,26)+colline(112,84,[(0,70),(60,66),(112,72)],FG)+foret([(0,70),(60,66),(112,72)],FG,6,17,24,38),
 'moto':lambda:mont(112,84,[(-8,64),(30,26),(54,52),(84,18),(120,60)],3,FAR,FARS,12,3)+colline(112,84,[(0,64),(50,56),(112,66)],H1)+colline(112,84,[(0,76),(60,70),(112,78)],FG),
 'velo':lambda:colline(112,84,[(0,44),(50,36),(112,46)],MID)+foret([(0,44),(50,36),(112,46)],MID,5,13,12,20)+f'<rect y="52" width="112" height="16" fill="{LAC}"></rect>'+colline(112,84,[(0,66),(60,62),(112,68)],H2),
 'roller':lambda:mont(112,84,[(-8,50),(40,34),(70,46),(96,32),(120,50)],8,MID,MIDS,None,3)+f'<rect y="50" width="112" height="20" fill="{LAC}"></rect>'+colline(112,84,[(0,68),(40,64),(112,70)],FG)+foret([(0,68),(40,64),(112,70)],FG,9,26,20,30,((24,112),))}

# --- carte dessinée dans le style d'OpenStreetMap ---
OF='#B5D6A4';OP='#DCEBC3';OE='#A9D2DE';OT='#8DB97C'
def lisse(p,ferme=False):
    q=[p[-1]]+p+[p[0],p[1]] if ferme else [p[0]]+p+[p[-1]]
    d=f'M{p[0][0]:.0f} {p[0][1]:.0f}'
    for i in range(1,len(q)-2):
        a,b,c,e=q[i-1],q[i],q[i+1],q[i+2]
        d+=f'C{b[0]+(c[0]-a[0])/6:.0f} {b[1]+(c[1]-a[1])/6:.0f} {c[0]-(e[0]-b[0])/6:.0f} {c[1]-(e[1]-b[1])/6:.0f} {c[0]:.0f} {c[1]:.0f}'
    return d+('Z' if ferme else '')
def tache(cx,cy,rx,ry,r,n=9): return lisse([(cx+rx*r.uniform(.75,1.2)*math.cos(2*math.pi*k/n),cy+ry*r.uniform(.75,1.2)*math.sin(2*math.pi*k/n)) for k in range(n)],True)
def osm(w,h,seed,trace=(),lac=None,prairies=(),routes=(),chemins=(),riviere=None,noms=()):
    R=random.Random(seed); o=f'<rect width="{w}" height="{h}" fill="{OF}"></rect>'
    o+=f'<path d="{"".join(tache(*p,R) for p in prairies)}" fill="{OP}"></path>'
    T=[]
    for a,b in zip(trace,trace[1:]): T+=[(a[0]+(b[0]-a[0])*k/4,a[1]+(b[1]-a[1])*k/4) for k in range(5)]
    for p in list(prairies)+([lac] if lac else []):
        T+=[(p[0]+p[2]*x,p[1]+p[3]*y+8) for x in (-.8,-.4,0,.4,.8) for y in (-.6,0,.6)]
    for x,y,*_ in noms: T+=[(x+k,y) for k in (-40,-20,0,20,40)]
    o+=f'<path d="{contours(w,h,seed)}" fill="none" stroke="{OT}" stroke-width="1.3"></path>'
    if riviere: o+=f'<path d="{lisse(riviere)}" fill="none" stroke="{OE}" stroke-width="5" stroke-linecap="round"></path>'
    if lac: o+=f'<path d="{tache(*lac,R)}" fill="{OE}"></path>'
    c=''.join(lisse(p) for p in chemins); o+=f'<path d="{c}" fill="none" stroke="#FFFFFF" stroke-width="3.5" stroke-opacity="0.75"></path><path d="{c}" fill="none" stroke="#C0603F" stroke-width="1.8" stroke-dasharray="5 4"></path>'
    t=''.join(lisse(p) for p in routes); o+=f'<path d="{t}" fill="none" stroke="#B9B58F" stroke-width="9"></path><path d="{t}" fill="none" stroke="#FFFDF0" stroke-width="6.5"></path>'
    for x,y,n,k in noms: o+=f'<text x="{x}" y="{y}" text-anchor="middle" font-family="Figtree, sans-serif" font-size="13" font-weight="600" fill="{"#2B6478" if k=="eau" else "#2F5138"}" stroke="#FFFFFF" stroke-width="3" stroke-linejoin="round" paint-order="stroke">{n}</text>'
    return o
def trait(d,l=5): return f'<path d="{d}" fill="none" stroke="{FG}" stroke-width="{l+4}" stroke-linecap="round" stroke-linejoin="round"></path><path d="{d}" fill="none" stroke="{Y}" stroke-width="{l}" stroke-linecap="round" stroke-linejoin="round"></path>'
def etang(w,h):
    c=[(0,h*.5),(w*.35,h*.46),(w*.7,h*.5),(w,h*.45)]; b=[(0,h*.86),(w*.4,h*.93),(w,h*.84)]
    return svg(w,h,f'<rect width="{w}" height="{h}" fill="{SKY}"></rect><circle cx="{w*.72:.0f}" cy="{h*.2:.0f}" r="{h*.1:.0f}" fill="{SUN}"></circle>'+mont(w,h,[(-10,h*.5),(w*.2,h*.22),(w*.42,h*.44),(w*.6,h*.14),(w*.85,h*.42),(w*1.05,h*.3)],4,FAR,FARS,h*.1,4)+colline(w,h,c,H1)+foret(c,H1,7,12,h*.12,h*.2)+f'<rect y="{h*.55:.0f}" width="{w}" height="{h*.45:.0f}" fill="{LAC}"></rect><path d="M{w*.1:.0f} {h*.66:.0f}h{w*.22:.0f}M{w*.55:.0f} {h*.62:.0f}h{w*.3:.0f}M{w*.38:.0f} {h*.74:.0f}h{w*.2:.0f}" stroke="#C5E2E6" stroke-width="2.5" stroke-linecap="round"></path>'+colline(w,h,b,FG)+foret(b,FG,9,20,h*.3,h*.55,((w*.22,w*.8),)),'border-radius: inherit; width: 100%; height: 100%')
