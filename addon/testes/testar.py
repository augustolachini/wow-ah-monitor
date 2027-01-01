"""Roda o dgfneer fora do jogo com os anúncios reais do último scan, confere as contas com o Python do site e desenha as telas em html."""
import ctypes as C, html, pathlib, re, sqlite3, struct, sys, zlib, base64
RAIZ = pathlib.Path(__file__).resolve().parents[2]
sys.path.insert(0, str(RAIZ / "codigo"))
SAI = pathlib.Path(sys.argv[1]); SAI.mkdir(exist_ok=True, parents=True)
l = C.CDLL("/Applications/Parallels Desktop.app/Contents/Frameworks/liblua.1.dylib")
l.luaL_newstate.restype = C.c_void_p; l.lua_tolstring.restype = C.c_void_p
l.lua_tolstring.argtypes = [C.c_void_p, C.c_int, C.POINTER(C.c_size_t)]
l.luaL_loadbufferx.argtypes = [C.c_void_p, C.c_char_p, C.c_size_t, C.c_char_p, C.c_char_p]
l.lua_pcallk.argtypes = [C.c_void_p, C.c_int, C.c_int, C.c_int, C.c_ssize_t, C.c_void_p]; l.lua_settop.argtypes = [C.c_void_p, C.c_int]; l.luaL_openlibs.argtypes = [C.c_void_p]
S = l.luaL_newstate(); l.luaL_openlibs(S)
def lua(cod, nome="teste"):
    b = cod.encode(); cod = b"local ok,r=xpcall(function() " + b + b" end,debug.traceback) return (ok and 'S' or 'E')..tostring(r)"
    e = l.luaL_loadbufferx(S, cod, len(cod), nome.encode(), None) or l.lua_pcallk(S, 0, 1, 0, 0, None)
    n = C.c_size_t(); p = l.lua_tolstring(S, -1, C.byref(n)); r = C.string_at(p, n.value).decode("utf-8", "replace"); l.lua_settop(S, 0)
    if e or r[0] == "E": raise SystemExit("ERRO LUA: " + r)
    return r[1:]
q = lambda s: '"' + str(s).replace("\\", "\\\\").replace('"', '\\"') + '"'
a = sqlite3.connect(f"file:{RAIZ/'inputs/anuncios.db'}?mode=ro", uri=True)
import nerfed_scraper as ns, regras
con = sqlite3.connect(f"file:{ns.DB}?mode=ro", uri=True)
hist = con.execute("select max(ts) from historico").fetchone()[0]
scan = a.execute("select ts from scans order by abs(ts-?) limit 1", (hist,)).fetchone()[0]
an = a.execute("select itemid,nome,pilha,lance,buyout from anuncios where scan=?", (scan,)).fetchall()
ic = dict(a.execute("select itemid,icone from info"))
lua(f"HORA0={scan+120}"); 
lua("ICONE={" + ",".join(f"[{i}]={q(v)}" for i, v in ic.items() if v) + "}")
inf = a.execute("select itemid,tipo,sub,slot,raridade,nivel from info").fetchall()
lua("INFO={" + ",".join("[%d]={%s,%s,%d,%d,%d}" % (i, q(t), q(s), sl or 0, r or 0, n or 0) for i, t, s, sl, r, n in inf) + "}")
REL = {1: "INVTYPE_HEAD", 2: "INVTYPE_NECK", 5: "INVTYPE_CHEST", 13: "INVTYPE_WEAPON", 17: "INVTYPE_2HWEAPON"}
il = a.execute("select itemid,raridade,ilvl,slot from info where ilvl is not null").fetchall()
lua("IL={" + ",".join("[%d]={%d,%d,%s}" % (i, r or 0, v or 0, q(REL.get(s, "INVTYPE_LEGS" if s else ""))) for i, r, v, s in il) + "}")
# sufixo de verdade de cada nome ("of the Bear"), tirado do arquivo do nerfed; sem ele, inventa um por nome repetido
nomes = {}
for i, n, *_ in an: nomes.setdefault(i, set()).add(n)
VARIOS = {i for i, s in nomes.items() if len(s) > 1}
lua("SUFIXO={" + ",".join(f"[{q(str(i) + n)}]={-k - 1}" for i in VARIOS for k, n in enumerate(sorted(nomes[i]))) + "}")
SUB = {}
for _, t, s, *_ in inf: SUB.setdefault(t, set()).add(s)
lua("SUBS={" + ",".join(f"[{q(t)}]={{{','.join(q(z) for z in sorted(s))}}}" for t, s in SUB.items()) + "}")
lua("ANUN={}")
for k in range(0, len(an), 5000):
    lua("for _,x in ipairs({" + ",".join("{%d,%s,%d,%d,%d}" % (i, q(n), p, round(b * 1e4), round(c * 1e4)) for i, n, p, b, c in an[k:k + 5000]) + "}) do ANUN[#ANUN+1]=x end")
aqui = pathlib.Path(__file__).parent
lua(f"assert(loadfile({q(aqui/'jogo.lua')}))()")
if (RAIZ / "inputs/blp/FRIZQT__.ttf").exists():  # largura real das letras; no jogo saem mais largas (medido num print)
    sys.path.append(str(aqui)); from fonte import Fonte
    LETRAS = "".join(map(chr, range(32, 127))) + "áàâãçéêíóôõúÁÀÂÃÇÉÊÍÓÔÕÚ·…–%º"
    lua("LARG={" + ",".join(n + "={esc=" + str(k) + "," + ",".join(f"[{q(c)}]={F.largura(c, 1):.4f}" for c in LETRAS) + "}" for n, k in (("FRIZQT__", 1.16), ("ARIALN", 1.1), ("MORPHEUS", 1.1)) for F in [Fonte(RAIZ / f"inputs/blp/{n}.ttf")]) + "}")
lua(f"assert(loadfile({q(aqui/'ficha.lua')}))()")  # talentos, conquistas, facções...
import os
ad = pathlib.Path(os.environ.get("DGF_PASTA", RAIZ / "addon/dgfneer"))
HI = pathlib.Path(os.environ.get("DGF_HIST", RAIZ / "addon/dgfneer_historico"))
if not os.environ.get("DGF_SEM_HIST"):
    for x in (HI / "dgfneer_historico.toc").read_text().split():  # o scan pronto só entra quando o teste pede: os outros começam sem preços
        if x.endswith(".lua") and (os.environ.get("DGF_PRONTO") or not x.startswith("Scan_")): lua(f"assert(loadfile({q(HI/x)}))()", x)
lua("NS={}")
arqs = [x.strip() for x in (ad / "dgfneer.toc").read_text().splitlines() if x.strip().endswith(".lua")]
for f in arqs: lua(f"assert(loadfile({q(ad/f)}))('dgfneer',NS)", f)
print("carregou", len(arqs), "arquivos;", len(an), "anúncios")
if not os.environ.get("DGF_BLIZZ"): lua("DGFNEER_DB={cfg={blizz=false}}")
lua("evento('ADDON_LOADED','dgfneer') evento('PLAYER_LOGIN')")

def png(tga):
    b = tga.read_bytes(); w, h = struct.unpack("<HH", b[12:16]); d = b[18:]
    raw = b"".join(b"\0" + b"".join(bytes((d[(y * w + x) * 4 + 2], d[(y * w + x) * 4 + 1], d[(y * w + x) * 4], d[(y * w + x) * 4 + 3])) for x in range(w)) for y in range(h - 1, -1, -1))
    k = lambda t, z: struct.pack(">I", len(z)) + t + z + struct.pack(">I", zlib.crc32(t + z))
    return "data:image/png;base64," + base64.b64encode(b"\x89PNG\r\n\x1a\n" + k(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0)) + k(b"IDAT", zlib.compress(raw)) + k(b"IEND", b"")).decode()
FF = "".join(f"@font-face{{font-family:{n};src:url({os.environ['DGF_BLP']}/{n}.ttf)}}" for n in ("FRIZQT__", "MORPHEUS", "ARIALN")) if os.environ.get("DGF_BLP") else ""
BLP = os.environ.get("DGF_BLP", "")  # pasta com texturas e fontes do jogo (só para a prévia do visual Blizzard; não vai para o addon nem para o site)
IMG = {f.stem: png(f) for f in (ad / "img").glob("*.tga")}
def esc(t):
    t = html.escape(t); n = 0
    def r(m):
        nonlocal n
        if m[0] == "|r": s = "</span>" * n; n = 0; return s
        n += 1; return f'<span style="color:#{m[1][2:]}">'
    t = re.sub(r"\|c([0-9a-f]{8})|\|r", r, t); return t + "</span>" * n
def tela(nome):
    o = []
    for ln in lua("return desenho()").split("\n"):
        t, x, y, w, h, z, r, g, b, al, tex, uv, px, py, jh, tam, fw, tx = ln.split("\t"); x, y, w, h, z = map(float, (x, y, w, h, z)); cor = f"rgba({float(r)*255:.0f},{float(g)*255:.0f},{float(b)*255:.0f},{al})"
        if t == "Backdrop":
            m = int(float(px)); e = float(py); o.append(f'<i style="left:{x+m}px;top:{y+m}px;width:{w-2*m}px;height:{h-2*m}px;z-index:{int(z)};background:{cor}"></i>')
            if tex:
                n = tex.split(chr(92))[-1]; c = [float(v) for v in uv.split(",")]; u = f"url({BLP}/{n}.9.png) 33.33% / {e}px / 0 repeat"
                pinta = f"border:{e}px solid transparent;border-image:{u}" if min(c[:3]) == 1 else f"background:rgb({c[0]*255:.0f},{c[1]*255:.0f},{c[2]*255:.0f});-webkit-mask-box-image:url({BLP}/{n}.9.png) 33.33% / {e}px / 0 repeat"
                o.append(f'<i style="box-sizing:border-box;left:{x}px;top:{y}px;width:{w}px;height:{h}px;z-index:{int(z)+1};{pinta}"></i>')
        elif t == "Texture":
            st = f"left:{x:.2f}px;top:{y:.2f}px;width:{w:.2f}px;height:{h:.2f}px;z-index:{int(z)};"
            m = re.search(r"img\\(\w+)\.tga", tex)
            if m and m[1].startswith(("goblin", "cor_")): st += f"background:url({IMG[m[1]]}) center/100% 100%"
            elif m:
                u = list(map(float, uv.split(","))) if uv else [0, 1, 0, 1]; sw, sh = w / (u[1] - u[0]), h / (u[3] - u[2])
                st += f"background:{cor};-webkit-mask:url({IMG[m[1]]}) {-u[0]*sw:.2f}px {-u[2]*sh:.2f}px/{sw:.2f}px {sh:.2f}px no-repeat"
            elif tex and "Icons" not in tex:
                u = list(map(float, uv.split(","))) if uv else [0, 1, 0, 1]; sw, sh = w / (u[1] - u[0]), h / (u[3] - u[2]); g_ = f"url('{BLP}/{tex[10:].replace(chr(92), '_')}.png')"
                pos = f"{-u[0]*sw:.2f}px {-u[2]*sh:.2f}px/{sw:.2f}px {sh:.2f}px no-repeat"
                st += f"background:{g_} {pos},linear-gradient({cor},{cor});background-blend-mode:multiply;-webkit-mask:{g_} {pos};" + ("mix-blend-mode:screen;" if px == "ADD" else "")
            elif tex: st += f"background:url(https://wow.zamimg.com/images/wow/icons/large/{tex.split(chr(92))[-1].lower()}.jpg) center/114%"
            else: st += f"background:{cor}"
            o.append(f'<i style="{st}"></i>')
        elif tx.strip("\1"):
            som = tx[0] == "\1"; tx = tx.strip("\1")
            ax = x if px == "L" else x + w if px == "R" else x + w / 2; ay = y if py == "T" else y + h if py == "B" else y + h / 2
            if t == "EditBox": ax, ay, px, py = x, y + h / 2, "L", "C"
            st = f"left:{ax:.2f}px;top:{ay:.2f}px;transform:translate({dict(L=0,C=-50,R=-100)[px]}%,{dict(T=0,C=-50,B=-100)[py]}%);z-index:{int(z)+3};color:{cor};font-size:{float(tam)}px;text-align:{jh.split(chr(44))[0].lower()};" + (f"font-family:{jh.split(chr(44))[1].split(chr(46))[0]};letter-spacing:0;{'text-shadow:1px 1px 0 #000;' if som else str()}" if BLP and "," in jh else "")
            fw = float(fw); st += f"width:{fw}px;white-space:pre-line;" if fw else "white-space:nowrap;"
            if t == "EditBox": st += f"width:{w}px;overflow:hidden;"  # o jogo corta o texto na borda do campo
            if fw and h: st += f"height:{h}px;overflow:hidden;"
            o.append(f'<b style="{st}">{esc(tx)}</b>')
    (SAI / f"{nome}.html").write_text(f'''<!doctype html><meta charset=utf-8><title>{nome}</title><style>{FF}body{{margin:0;background:#3b4a3a;width:940px;height:700px;overflow:hidden}}#j{{position:absolute;left:0;top:-70px}}i,b{{position:absolute;font:400 12px/1.12 "Arial Narrow",Arial;letter-spacing:.16em;}}</style><div id=j>{"".join(o)}</div><script>
// textos que encostam em outro texto ou saem da janela
window.bate=()=>{{const b=[...document.querySelectorAll('b')].map(e=>{{const g=document.createRange();g.selectNodeContents(e);const q=g.getBoundingClientRect(),c=e.getBoundingClientRect(),h=e.style.overflow=='hidden';return{{t:e.textContent,z:+e.style.zIndex,l:q.left,r:h?Math.min(q.right,c.right):q.right,a:q.top,b:h?Math.min(q.bottom,c.bottom):q.bottom}}}}).filter(x=>x.t.trim());const o=[];
for(let i=0;i<b.length;i++)for(let j=i+1;j<b.length;j++){{const x=b[i],y=b[j];if(Math.min(x.r,y.r)-Math.max(x.l,y.l)>-3&&Math.min(x.b,y.b)-Math.max(x.a,y.a)>4)o.push(x.t+' | '+y.t)}}for(const x of b)if(x.r>898)o.push('fora: '+x.t);return o}}</script>''')
if __name__ == "__main__":
    exec((aqui / os.environ.get("DGF_ROTEIRO", "roteiro.py")).read_text())
