# Lê e grava PNG sem biblioteca.
import zlib,struct,sys
def ler(p):
    b=open(p,'rb').read();i=8;d=b''
    while i<len(b):
        n,t=struct.unpack('>I4s',b[i:i+8]);c=b[i+8:i+8+n];i+=12+n
        if t==b'IHDR':w,h,bd,ct=struct.unpack('>IIBB',c[:10])
        if t==b'IDAT':d+=c
    r=zlib.decompress(d);k={6:4,2:3}[ct];o=[];a=bytearray(w*k);s=w*k
    for y in range(h):
        f=r[y*(s+1)];l=bytearray(r[y*(s+1)+1:(y+1)*(s+1)])
        for x in range(s):
            A=l[x-k] if x>=k else 0;B=a[x];C=a[x-k] if x>=k else 0
            if f==1:v=A
            elif f==2:v=B
            elif f==3:v=(A+B)//2
            elif f==4:
                q=A+B-C;pa,pb,pc=abs(q-A),abs(q-B),abs(q-C);v=A if pa<=pb and pa<=pc else B if pb<=pc else C
            else:v=0
            l[x]=(l[x]+v)&255
        o.append(l);a=l
    return w,h,k,o
if __name__=="__main__":
    for n,cx,cy in (("AchievementFrame_UI-Achievement-Category-Background",80,15),("Buttons_UI-Panel-Button-Up",40,10),("Buttons_UI-Panel-Button-Disabled",40,10)):
        w,h,k,o=ler(f"{sys.argv[1]}/{n}.png");print(n,w,h)
        print(" col",cx,[(y,tuple(o[y][cx*k:cx*k+k])) for y in range(h)])
        print(" lin",cy,[(x,tuple(o[cy][x*k:x*k+k])) for x in list(range(0,14))+list(range(76,84))+list(range(154,170)) if x<w])
