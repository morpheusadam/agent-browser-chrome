import math, sys
from PIL import Image, ImageDraw, ImageFilter
S=1024; img=Image.new("RGBA",(S,S),(0,0,0,0)); d=ImageDraw.Draw(img)
d.rounded_rectangle([0,0,S-1,S-1],radius=210,fill=(250,249,245,255))          # cream tile
cx,cy,R=S*0.5,S*0.52,S*0.36; pts=[]
for i in range(360):                                                            # organic blob
    a=math.radians(i); r=R*(1+0.07*math.sin(2*a+0.6)+0.05*math.sin(3*a+1.9)+0.03*math.cos(5*a))
    pts.append((cx+r*math.cos(a)*1.02,cy+r*math.sin(a)*0.97))
d.polygon(pts,fill=(217,119,87,255))
# squiggle
line=[]; base=S*0.62; a=42; b=112; h=S*0.23; x0=S*0.25
for k in range(60):  # lead-in from the left, slightly below baseline
    u=k/59; line.append((S*0.075+(x0-S*0.075)*u, base+S*0.025*(1-u)**2))
for k in range(800):
    t=4*math.pi*k/799; line.append((x0+a*t+b*math.sin(t), base-h*(1-math.cos(t))/2))
ex,ey=line[-1]
for k in range(1,80):  # tail sweeping up-right
    u=k/79; line.append((ex+(S*0.93-ex)*u, ey-S*0.085*math.sin(u*math.pi/2)))
w=46
for p,q in zip(line,line[1:]): d.line([p,q],fill=(20,20,19,255),width=w)
for p in line[::3]+[line[0],line[-1]]: d.ellipse([p[0]-w/2,p[1]-w/2,p[0]+w/2,p[1]+w/2],fill=(20,20,19,255))
img=img.filter(ImageFilter.SMOOTH)
out=sys.argv[1]; img.resize((512,512),Image.LANCZOS).save(out+".png")
img.resize((256,256),Image.LANCZOS).save(out+".ico",sizes=[(256,256),(64,64),(48,48),(32,32),(24,24),(16,16)])
