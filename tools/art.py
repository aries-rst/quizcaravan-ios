"""Draws the game's own artwork (map, city badges, pattern, icon): art.py <out>. Needs rsvg-convert and Pillow."""
import math, os, random, subprocess, sys
from PIL import Image
OUT = sys.argv[1]; os.makedirs(OUT, exist_ok=True)
C = dict(flags=("#F2604E", "#B3261E"), capitals=("#1DB5A4", "#08665E"), truelie=("#9468EC", "#4F2AA0"), sea=("#2E93E6", "#0C4488"), animals=("#5FB04A", "#22601F"), dino=("#E0A038", "#8A5210"), dogs=("#EE8547", "#9C4212"), cats=("#EE6699", "#A3245A"), authors=("#C08A58", "#6B4021"), weapons=("#7F93B5", "#3A4B69"), movies=("#5A63DC", "#262A85"))

def star8(cx, cy, r, rot=0):
    """the eight-pointed star of Samarkand tiles"""
    p = []
    for i in range(16):
        a = math.pi * i / 8 + rot; q = r if i % 2 == 0 else r * 0.80
        p.append(f"{cx + q * math.sin(a):.2f} {cy - q * math.cos(a):.2f}")
    return "M" + "L".join(p) + "Z"

ART = {
"flags": '''<path d="M62 150L118 52M138 150L82 52" stroke="#6B3A1E" stroke-width="7" stroke-linecap="round"/><circle cx="119" cy="50" r="6" fill="#FFD66B"/><circle cx="81" cy="50" r="6" fill="#FFD66B"/>
<path d="M117 56C132 48 142 68 160 58L146 92C130 100 118 82 100 88Z" fill="#fff"/><path d="M111 67C126 60 138 79 155 69L151 80C134 89 122 71 106 77Z" fill="#1DB5A4"/>
<path d="M83 56C68 48 58 68 40 58L54 92C70 100 82 82 100 88Z" fill="#FFD66B"/><path d="M89 67C74 60 62 79 45 69L49 80C66 89 78 71 94 77Z" fill="#F2F0FF"/>''',
"capitals": '''<path d="M44 146V78h12v68zM144 146V78h12v68z" fill="#E9C48A"/><path d="M41 78h18v-7H41zM141 78h18v-7h-18z" fill="#FFF1D2"/><path d="M43 71c0-10 14-10 14 0zM143 71c0-10 14-10 14 0z" fill="#7FF0E0"/><path d="M50 62v-8M150 62v-8" stroke="#FFD66B" stroke-width="3" stroke-linecap="round"/>
<path d="M76 82C70 62 88 56 100 40C112 56 130 62 124 82Z" fill="#7FF0E0"/><path d="M88 82C84 66 94 58 100 46C106 58 116 66 112 82Z" fill="#39CDBC"/><path d="M100 42v-13" stroke="#FFD66B" stroke-width="4" stroke-linecap="round"/><rect x="74" y="80" width="52" height="8" rx="2" fill="#FFF1D2"/>
<path d="M66 88h68v58H66z" fill="#F6D9A4"/><path d="M80 146v-30c0-10 12-12 20-22 8 10 20 12 20 22v30z" fill="#0B5F78"/><path d="M89 146v-24c0-7 6-8 11-14 5 6 11 7 11 14v24z" fill="#FFB44A"/><path d="M69 94h6v46h-6zM125 94h6v46h-6z" fill="#1DA091"/><path d="M36 146h128v9H36z" fill="#C98F4E"/>''',
"truelie": '''<path d="M100 42a58 58 0 0 0 0 116z" fill="#3DD6B5"/><path d="M100 42a58 58 0 0 1 0 116z" fill="#FF9A4D"/><path d="M100 36a64 64 0 1 0 .1 0zM100 46a54 54 0 1 1-.1 0z" fill="#FFF1D2" fill-rule="evenodd"/><path d="M100 46L92 74L108 100L92 128L100 154" fill="none" stroke="#FFF1D2" stroke-width="7" stroke-linejoin="round"/><path d="M58 101l11 12 17-25" fill="none" stroke="#fff" stroke-width="9" stroke-linecap="round" stroke-linejoin="round"/><path d="M118 89l21 23M139 89l-21 23" stroke="#fff" stroke-width="9" stroke-linecap="round"/>''',
"sea": '''<path d="M92 66C92 50 78 48 72 54M92 66C92 50 106 48 112 54" fill="none" stroke="#C9F2FF" stroke-width="7" stroke-linecap="round"/><path d="M40 110C40 84 66 74 94 76C122 78 128 104 146 102C152 100 152 92 146 86C140 80 146 72 154 78C160 72 168 80 162 88C160 112 146 142 104 142C62 142 40 132 40 110Z" fill="#17356E"/><path d="M41 114C46 134 70 142 104 142C120 142 132 137 141 130C112 134 66 134 41 114Z" fill="#E6F7FF"/><path d="M58 129c2 4 4 6 6 8M74 133c2 3 3 5 5 7M92 135c1 3 2 4 3 6" stroke="#9CCBE8" stroke-width="3" stroke-linecap="round"/><circle cx="64" cy="105" r="5" fill="#fff"/><circle cx="65" cy="105" r="2.500" fill="#0B1838"/><path d="M96 116c4 14 16 18 24 16-2-10-10-18-24-16z" fill="#0F2756"/><path d="M36 150c10-8 18 6 30 0s20-6 32 0 20 6 32 0 22-6 34 0" fill="none" stroke="#8FE0F5" stroke-width="6" stroke-linecap="round"/>''',
"animals": '''<circle cx="62" cy="62" r="17" fill="#E8792B"/><circle cx="138" cy="62" r="17" fill="#E8792B"/><circle cx="62" cy="63" r="9" fill="#FFE3C2"/><circle cx="138" cy="63" r="9" fill="#FFE3C2"/><path d="M100 48C140 48 154 74 154 102C154 134 130 154 100 154C70 154 46 134 46 102C46 74 60 48 100 48Z" fill="#FF9A3D"/><path d="M100 50v22M86 51l5 17M114 51l-5 17M48 92l20 5M47 108l19 1M52 124l17-4M152 92l-20 5M153 108l-19 1M148 124l-17-4" stroke="#33201A" stroke-width="7" stroke-linecap="round"/><ellipse cx="84" cy="128" rx="20" ry="17" fill="#FFF4E2"/><ellipse cx="116" cy="128" rx="20" ry="17" fill="#FFF4E2"/><path d="M90 111h20l-10 12z" fill="#D9486A" stroke="#D9486A" stroke-width="4" stroke-linejoin="round"/><path d="M100 122v8M100 130c-3 6-10 6-13 2M100 130c3 6 10 6 13 2" fill="none" stroke="#33201A" stroke-width="3.500" stroke-linecap="round"/><ellipse cx="78" cy="97" rx="9" ry="10" fill="#FFF4E2"/><ellipse cx="122" cy="97" rx="9" ry="10" fill="#FFF4E2"/><circle cx="79" cy="98" r="6" fill="#33201A"/><circle cx="121" cy="98" r="6" fill="#33201A"/><circle cx="81" cy="96" r="2" fill="#fff"/><circle cx="123" cy="96" r="2" fill="#fff"/>''',
"dino": '''<path d="M36 128C54 126 58 100 82 94C98 90 108 96 116 88C124 78 120 58 134 50C146 43 162 50 162 60C162 68 152 70 144 69C140 86 142 104 132 118C126 126 124 130 124 148H108L106 132H88L84 148H68L68 126C58 132 48 134 36 128Z" fill="#3E9C5B"/><path d="M144 69C140 86 142 104 132 118C122 130 96 130 80 124C104 126 124 114 128 94C130 82 132 70 144 69Z" fill="#A9E2A0"/><path d="M78 95l5-11 8 8 6-11 8 11 8-8 2 10M120 80l-9-5 9-6M122 64l-8-6 11-3" fill="#FFB44A" stroke="#FFB44A" stroke-width="3" stroke-linejoin="round"/><circle cx="143" cy="57" r="4.500" fill="#fff"/><circle cx="144" cy="57" r="2.400" fill="#16301E"/><path d="M150 63c4 1 7 0 9-2" stroke="#16301E" stroke-width="2.500" stroke-linecap="round" fill="none"/><path d="M34 148h132" stroke="#5E360A" stroke-width="7" stroke-linecap="round"/>''',
"dogs": '''<path d="M100 46C132 46 146 68 146 98C146 134 124 156 100 156C76 156 54 134 54 98C54 68 68 46 100 46Z" fill="#F3C38B"/><path d="M100 46C132 46 146 68 146 98C146 106 144 114 142 120C128 116 122 96 110 74C106 64 104 54 100 46Z" fill="#9A5327"/><path d="M66 56C44 52 36 74 38 98C40 118 54 122 60 110C66 96 64 78 74 62Z" fill="#7A3D1A"/><path d="M134 56C156 52 164 74 162 98C160 118 146 122 140 110C134 96 136 78 126 62Z" fill="#6A3214"/><ellipse cx="100" cy="126" rx="27" ry="23" fill="#FFF4E2"/><path d="M88 108C88 100 112 100 112 108C112 116 104 120 100 120C96 120 88 116 88 108Z" fill="#2E1A12"/><path d="M100 120v8M100 128c-4 6-12 6-15 1M100 128c4 6 12 6 15 1" stroke="#2E1A12" stroke-width="3.500" fill="none" stroke-linecap="round"/><path d="M93 134c0 16 14 16 14 0z" fill="#F0607A"/><circle cx="80" cy="92" r="7.500" fill="#2E1A12"/><circle cx="120" cy="92" r="7.500" fill="#2E1A12"/><circle cx="82.500" cy="89.500" r="2.600" fill="#fff"/><circle cx="122.500" cy="89.500" r="2.600" fill="#fff"/>''',
"cats": '''<path d="M50 44L84 60H116L150 44C156 70 156 90 152 108C147 136 124 152 100 152C76 152 53 136 48 108C44 90 44 70 50 44Z" fill="#E9E4F2"/><path d="M57 57L74 65L56 80ZM143 57L126 65L144 80Z" fill="#FFA9C6"/><path d="M100 60v18M87 61l3 14M113 61l-3 14M50 112l14-2M52 124l14-5M150 112l-14-2M148 124l-14-5" stroke="#8E84A8" stroke-width="6" stroke-linecap="round"/><path d="M64 98c6-12 20-12 26 0-6 10-20 10-26 0zM110 98c6-12 20-12 26 0-6 10-20 10-26 0z" fill="#7FE07A"/><ellipse cx="77" cy="98" rx="3.600" ry="8" fill="#241542"/><ellipse cx="123" cy="98" rx="3.600" ry="8" fill="#241542"/><path d="M92 114h16l-8 9z" fill="#F0607A" stroke="#F0607A" stroke-width="3" stroke-linejoin="round"/><path d="M100 123v5M100 128c-3 6-11 6-14 1M100 128c3 6 11 6 14 1" stroke="#5B4F78" stroke-width="3.500" fill="none" stroke-linecap="round"/><path d="M72 120L38 114M72 127L40 132M128 120L162 114M128 127L160 132" stroke="#fff" stroke-width="3" stroke-linecap="round"/>''',
"authors": '''<path d="M34 74C58 62 84 64 100 78C116 64 142 62 166 74V144C142 134 116 136 100 150C84 136 58 134 34 144Z" fill="#8E2F3C"/><path d="M42 68C64 58 86 62 100 76V142C86 130 64 128 42 136Z" fill="#FFF6E2"/><path d="M158 68C136 58 114 62 100 76V142C114 130 136 128 158 136Z" fill="#F3E1BE"/><path d="M54 82c12-4 24-3 34 4M54 97c12-4 24-3 34 4M54 112c12-4 24-3 34 4M112 101c10-7 22-8 34-4M112 116c10-7 22-8 34-4" stroke="#C6A477" stroke-width="5" stroke-linecap="round" fill="none"/><path d="M112 102C112 70 128 44 160 32C164 62 146 88 120 92Z" fill="#6FE3D2"/><path d="M110 108C118 82 134 58 156 38" stroke="#1B8E80" stroke-width="4" stroke-linecap="round" fill="none"/>''',
"weapons": '''<g stroke-linecap="round"><path id="a" d="M52 150C84 138 128 98 146 46C156 92 118 142 62 158Z" fill="#EDF3FA"/><path d="M148 150C116 138 72 98 54 46C44 92 82 142 138 158Z" fill="#CBD8E8"/><path d="M46 140l18 22M154 140l-18 22" stroke="#FFD66B" stroke-width="8"/><path d="M54 152l-12 12M146 152l12 12" stroke="#7A3D1A" stroke-width="10"/></g><circle cx="100" cy="100" r="40" fill="#FFD66B"/><circle cx="100" cy="100" r="33" fill="#B3261E"/><path d="STAR" fill="#FFD66B"/><circle cx="100" cy="100" r="9" fill="#FFF1D2"/><g fill="#A8741A"><circle cx="100" cy="63.500" r="2.500"/><circle cx="100" cy="136.500" r="2.500"/><circle cx="63.500" cy="100" r="2.500"/><circle cx="136.500" cy="100" r="2.500"/></g>'''.replace("STAR", star8(100, 100, 25)),
"movies": '''<path d="M44 86h112v62a8 8 0 0 1-8 8H52a8 8 0 0 1-8-8z" fill="#20183F"/><path d="M44 86h112v16H44z" fill="#fff"/><path d="M54 86h16l-10 16H44v-1zM86 86h16l-10 16H76zM118 86h16l-10 16h-16zM150 86h6v15h-15z" fill="#20183F"/><g transform="rotate(-14 44 84)"><path d="M44 66h112v17H44z" fill="#fff"/><path d="M46 66h16l10 17H56zM78 66h16l10 17H88zM110 66h16l10 17h-16zM142 66h14v17h-4z" fill="#20183F"/></g><path d="M100 107l6.500 13.500 14.500 2-10.500 10.500 2.500 15-13-7-13 7 2.500-15L79 122.500l14.500-2z" fill="#FFD66B" stroke="#FFD66B" stroke-width="3" stroke-linejoin="round"/>''',
}
def badge(k, frame=True):
    a, b = C[k]
    return f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 200 206"><defs><linearGradient id="g" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#FFF0B8"/><stop offset=".5" stop-color="#F3B843"/><stop offset="1" stop-color="#C47A1C"/></linearGradient><radialGradient id="i" cx=".5" cy=".32" r=".75"><stop offset="0" stop-color="{a}"/><stop offset="1" stop-color="{b}"/></radialGradient></defs>
<path d="{star8(100, 107, 96)}" fill="#2A0F2E" opacity=".35" stroke="#2A0F2E" stroke-width="6" stroke-linejoin="round"/><path d="{star8(100, 100, 95)}" fill="url(#g)" stroke="url(#g)" stroke-width="7" stroke-linejoin="round"/><path d="{star8(100, 100, 85)}" fill="url(#i)" stroke="url(#i)" stroke-width="4" stroke-linejoin="round"/><path d="{star8(100, 100, 79)}" fill="none" stroke="#fff" stroke-opacity=".28" stroke-width="1.600"/><g transform="translate(100 100) scale(.92) translate(-100 -100)">{ART[k]}</g></svg>'''

# --- a two-humped camel with a rug and bags, 120 x 100, feet at y = 100
def camel(x, y, s, body="#C98242", dark="#8F5226", rug="#C8372D", flip=False, load=True):
    f = f"translate({x} {y}) scale({-s if flip else s} {s}) translate(-60 -100)"
    return f'''<g transform="{f}"><path d="M30 62L26 98h7l7-30zM72 62l4 36h7l1-38z" fill="{dark}"/><path d="M12 52C8 58 8 66 10 72" stroke="{dark}" stroke-width="3" fill="none" stroke-linecap="round"/><circle cx="10" cy="73" r="3" fill="{dark}"/>
<path d="M12 60C10 46 18 38 26 36C28 22 40 18 45 34C47 40 51 40 53 34C57 18 70 22 73 36C80 38 88 44 92 40C98 34 95 18 100 11C103 6 111 6 116 10C120 13 119 19 114 20L107 20C105 34 106 50 96 58C90 63 86 64 84 68L86 98H79L73 70C62 74 46 74 36 70L34 98H27L24 70C17 70 13 66 12 60Z" fill="{body}"/><path d="M100 10l-1-6 5 4z" fill="{dark}"/><circle cx="108" cy="12.500" r="1.500" fill="#2A1320"/><path d="M96 22C98 36 98 46 90 54" stroke="{dark}" stroke-width="2" fill="none" opacity=".5"/>
''' + (f'''<path d="M33 35C40 42 58 42 66 35L70 60C58 66 42 66 30 60Z" fill="{rug}"/><path d="M31 54C42 60 58 60 69 54L70 60C58 66 42 66 30 60Z" fill="#FFD66B"/><path d="M36 46l4-4 4 4-4 4zM46 47l4-4 4 4-4 4zM56 46l4-4 4 4-4 4z" fill="#7FF0E0"/><path d="M33 62v5M41 64v5M50 65v5M59 64v5M67 62v5" stroke="#FFD66B" stroke-width="2" stroke-linecap="round"/>''' if load else "") + f'<path d="M106 20l1 5M102 9C104 14 104 18 103 22" stroke="{rug}" stroke-width="2.500" fill="none" stroke-linecap="round"/></g>'

def dome(x, y, w, h, c, c2, wall):
    """a wall with an onion dome; x is the centre, y the ground"""
    r = w / 2; t = y - h
    return f'<path d="M{x-r} {y}V{t}H{x+r}V{y}Z" fill="{wall}"/><path d="M{x-r*.86} {t}C{x-r*1.15} {t-r*1.0} {x-r*.35} {t-r*1.2} {x} {t-r*1.9}C{x+r*.35} {t-r*1.2} {x+r*1.15} {t-r*1.0} {x+r*.86} {t}Z" fill="{c}"/><path d="M{x} {t-r*1.9}C{x+r*.35} {t-r*1.2} {x+r*1.15} {t-r*1.0} {x+r*.86} {t}H{x+r*.2}C{x+r*.5} {t-r} {x+r*.1} {t-r*1.2} {x} {t-r*1.9}Z" fill="{c2}"/><path d="M{x} {t-r*1.85}v{-r*.45}" stroke="#FFD66B" stroke-width="{max(1.2,r*.12)}" stroke-linecap="round"/>'
def minaret(x, y, w, h, wall, c):
    return f'<path d="M{x-w*.5} {y}L{x-w*.36} {y-h}H{x+w*.36}L{x+w*.5} {y}Z" fill="{wall}"/><path d="M{x-w*.6} {y-h}h{w*1.2}v{-w*.35}h{-w*1.2}z" fill="#FFE2AE"/><path d="M{x-w*.45} {y-h-w*.35}c0 {-w*.9} {w*.9} {-w*.9} {w*.9} 0z" fill="{c}"/><path d="M{x-w*.43} {y-h*.75}h{w*.86}M{x-w*.46} {y-h*.45}h{w*.92}" stroke="{c}" stroke-width="{w*.22}"/>'
def palm(x, y, s, c="#1E7A5C"):
    return f'<g transform="translate({x} {y}) scale({s})"><path d="M-3 0C-1 -20 0 -36 6 -52L10 -51C6 -34 5 -18 5 0Z" fill="#7A3F22"/><g fill="{c}"><path d="M8 -52C-8 -66 -26 -58 -30 -44C-18 -52 -6 -54 8 -52Z"/><path d="M8 -52C22 -68 42 -60 46 -44C34 -52 22 -54 8 -52Z"/><path d="M8 -52C-6 -52 -18 -40 -16 -26C-10 -38 -4 -46 8 -52Z"/><path d="M8 -52C22 -52 34 -40 32 -26C26 -38 20 -46 8 -52Z"/><path d="M8 -52C4 -70 -8 -76 -18 -74C-8 -70 0 -64 8 -52ZM8 -52C12 -70 24 -76 34 -74C24 -70 16 -64 8 -52Z"/></g><circle cx="6" cy="-49" r="3" fill="#FFB44A"/><circle cx="11" cy="-48" r="3" fill="#E8792B"/></g>'
def yurt(x, y, s):
    return f'<g transform="translate({x} {y}) scale({s})"><path d="M-34 0V-24H34V0Z" fill="#FFF1D8"/><path d="M-38 -23C-26 -44 -12 -50 0 -50C12 -50 26 -44 38 -23Z" fill="#F0D3A4"/><path d="M0 -50C12 -50 26 -44 38 -23H16C14 -36 8 -46 0 -50Z" fill="#D9B27C"/><path d="M-34 -24h68v6h-68z" fill="#C8372D"/><path d="M-9 0v-20h18V0z" fill="#8E2F3C"/><path d="M-6 -50c0 -5 12 -5 12 0z" fill="#8E5A2B"/><path d="M-30 -21l4 -2 4 2 -4 2zM-18 -21l4 -2 4 2 -4 2zM14 -21l4 -2 4 2 -4 2zM24 -21l4 -2 4 2 -4 2z" fill="#FFD66B"/></g>'
def stars(n, w, h, seed, y0=0):
    r = random.Random(seed); return "".join(f'<circle cx="{r.uniform(0,w):.1f}" cy="{y0+r.uniform(0,h):.1f}" r="{r.choice([.7,.9,1.2,1.7])}" fill="#FFF3CF" opacity="{r.uniform(.35,.95):.2f}"/>' for _ in range(n))

SKY = dict(sun=["#2B1656", "#7A2F74", "#E8645A", "#FFB35C", "#FFD98A"], night=["#0E0B33", "#1F1552", "#3E2374", "#7A3A86", "#C75F7E"])
def hero(kind):
    s = SKY[kind]; n = kind == "night"; W, H = 430, 420
    m1, m2, wall = ("#3B2168", "#2C1956", "#4A2A72") if n else ("#A94470", "#83356E", "#6A2A62")
    d1, d2 = ("#5B3073", "#3F2162") if n else ("#F0A04B", "#E5893F")
    dc, dc2 = "#25B5A6", "#128478"
    g = "".join(f'<stop offset="{o}" stop-color="{c}"/>' for o, c in zip((0, .3, .55, .74, .85), s))
    b = f'<defs><linearGradient id="s" x1="0" y1="0" x2="0" y2="1">{g}</linearGradient><radialGradient id="u"><stop offset="0" stop-color="#FFF2C2" stop-opacity=".75"/><stop offset="1" stop-color="#FFD98A" stop-opacity="0"/></radialGradient></defs><rect width="{W}" height="{H}" fill="url(#s)"/>' + stars(90 if n else 26, W, 190 if n else 70, 5, 0 if n else 135)
    if n: b += '<circle cx="330" cy="92" r="70" fill="url(#u)" opacity=".5"/><path d="M340 62a32 32 0 1 0 22 50a27 27 0 1 1 -22 -50z" fill="#FFF0C4"/>'
    else: b += '<circle cx="215" cy="262" r="150" fill="url(#u)"/><circle cx="215" cy="262" r="62" fill="#FFEFB5"/>'
    b += f'<path d="M0 300L46 246L78 272L128 214L170 262L214 236L262 280L312 226L352 266L396 232L430 262V420H0Z" fill="{m1}" opacity=".75"/><path d="M128 214l-14 17 12-4 8 8 7-9 6 4z M312 226l-14 13 12-2 8 7 6-7 6 2z" fill="#FFF3E0" opacity=".75"/><path d="M0 322L60 284L110 312L176 274L236 316L300 286L364 314L430 282V420H0Z" fill="{m2}"/>'
    y = 338
    for a in (minaret(40, y, 13, 88, wall, dc), dome(78, y, 46, 34, dc, dc2, wall), dome(120, y, 26, 24, "#FFB44A" if not n else "#C98A4A", "#D9872E" if not n else "#8E5A3A", wall), minaret(148, y, 10, 64, wall, dc), dome(300, y, 30, 26, dc, dc2, wall), minaret(326, y, 11, 78, wall, dc), dome(362, y, 54, 40, dc, dc2, wall), minaret(400, y, 13, 96, wall, dc)): b += a
    b += f'<path d="M0 {y-14}h430v40H0z" fill="{wall}"/>' + "".join(f'<path d="M{x} {y-14}v-6h7v6z" fill="{wall}"/>' for x in range(2, 430, 13))
    r = random.Random(3); b += "".join(f'<path d="M{r.uniform(6,424):.0f} {y-r.uniform(1,8):.0f}h3v5h-3z" fill="#FFD66B" opacity=".9"/>' for _ in range(26))
    b += f'<path d="M0 340C70 318 140 352 226 338S370 322 430 342V420H0Z" fill="{d1}"/><path d="M0 340C70 318 140 352 226 338S370 322 430 342V346C370 328 312 330 226 344S70 326 0 346Z" fill="#FFE3A6" opacity="{.25 if n else .7}"/>'
    for i, (x, sc, rug) in enumerate(((118, .62, "#C8372D"), (206, .66, "#1B6FC2"), (298, .7, "#7A2F9A"))):
        yy = 384 + i * 1; b += f'<ellipse cx="{x-4}" cy="{yy}" rx="{44*sc}" ry="{4*sc}" fill="#5E2347" opacity=".35"/>' + camel(x, yy, sc, "#B9763E" if n else "#B86B32", "#6E3A28" if n else "#7E4222", rug)
    b += '<path d="M150 354C166 366 172 366 180 356M242 352C256 364 262 364 270 354" stroke="#5E2347" stroke-width="1.300" fill="none"/>'
    b += f'<path d="M0 388C90 368 160 402 250 390S380 376 430 392V420H0Z" fill="{d2}"/>'
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}">{b}</svg>'

STEP, TOP, N = 158, 92, 11
RH = TOP + N * STEP + 60
def mix(a, b, t): return "#" + "".join(f"{round(int(a[i:i+2],16)*(1-t)+int(b[i:i+2],16)*t):02X}" for i in (1, 3, 5))
def road():
    """the long way under the city badges: from the sunset sands to the starry night"""
    W, H = 430, RH; keys = ["#E5893F", "#DB7038", "#C4553F", "#9E3F55", "#74325F", "#4A2560", "#2B1A50", "#170F3A"]
    def col(t): t *= len(keys) - 1; i = min(int(t), len(keys) - 2); return mix(keys[i], keys[i + 1], t - i)
    b = f'<rect width="{W}" height="{H}" fill="{keys[0]}"/>'; k = 13
    for j in range(k):
        y = 20 + (H - 20) * j / k; c = col((j + .5) / k); s = 1 if j % 2 else -1
        p = f"M0 {y+18*s:.0f}C80 {y-34*s:.0f} 150 {y+40*s:.0f} 236 {y+4*s:.0f}S370 {y-40*s:.0f} 430 {y-6*s:.0f}"
        b += f'<path d="{p}V{H}H0Z" fill="{c}"/><path d="{p}" fill="none" stroke="#FFE3A6" stroke-width="2.500" opacity="{.45-.3*j/k:.2f}"/>'
        r = random.Random(j); b += "".join(f'<path d="M{x:.0f} {y+70+q:.0f}c14 -7 26 7 40 0" fill="none" stroke="#fff" stroke-width="2" opacity=".10" stroke-linecap="round"/>' for x, q in ((r.uniform(10, 370), r.uniform(0, 50)) for _ in range(3)))
    b += stars(70, W, H * .3, 9, H * .7)
    at = lambda i: (W * (.27 if i % 2 == 0 else .73), TOP + i * STEP)
    P = f"M{at(0)[0]} {at(0)[1]}"
    for i in range(1, N): a, e = at(i - 1), at(i); P += f"C{a[0]} {a[1]+STEP*.8:.0f} {e[0]} {e[1]-STEP*.8:.0f} {e[0]} {e[1]}"
    b += f'<path d="{P}" fill="none" stroke="#4A1D33" stroke-opacity=".28" stroke-width="25" stroke-linecap="round" transform="translate(0 4)"/><path d="{P}" fill="none" stroke="#FFE0A3" stroke-width="20" stroke-linecap="round"/><path d="{P}" fill="none" stroke="#C98A4A" stroke-width="3" stroke-linecap="round" stroke-dasharray="1 13"/>'
    side = lambda i, d=0: (W * (.80 if i % 2 == 0 else .20), TOP + i * STEP + d)
    x, y = side(0, 6); b += camel(x - 6, y + 14, .8, "#8F4A22", "#5E2B16")
    x, y = side(1, 10); b += f'<ellipse cx="{x}" cy="{y+6}" rx="52" ry="13" fill="#2AA7B8"/><ellipse cx="{x-6}" cy="{y+4}" rx="36" ry="6" fill="#7FE0E6" opacity=".7"/>' + palm(x - 34, y + 2, 1) + palm(x + 28, y - 2, .8)
    x, y = side(2, 14); b += yurt(x, y, 1.05)
    x, y = side(3, 14); b += minaret(x - 26, y, 11, 66, "#F0C68B", "#1DA091") + dome(x + 8, y, 44, 26, "#25B5A6", "#128478", "#F0C68B")
    x, y = side(4, 10); b += palm(x - 16, y, 1.1, "#2B8C63") + palm(x + 20, y + 5, .75, "#1E7A5C")
    x, y = side(5, 14); b += camel(x + 2, y, .74, "#A9683A", "#6E3A28", "#1B6FC2", True)
    x, y = side(6, 14); b += f'<g transform="translate({x} {y})"><path d="M-40 0V-34h12v10h10v-22h12v14h12v-8h12V-20h14V0z" fill="#B9766B"/><path d="M-40 0V-34h5V0zM-18 0v-46h4V0z" fill="#8E4F5C"/></g>'
    x, y = side(7, 14); b += yurt(x - 4, y, .95) + f'<path d="M{x+44} {y}c-9 -6 -4 -14 0 -20c4 6 9 14 0 20z" fill="#FFB44A"/><path d="M{x+44} {y}c-4 -3 -2 -7 0 -10c2 3 4 7 0 10z" fill="#FFF0B8"/>'
    x, y = side(8, 14); b += dome(x, y, 50, 30, "#1D9A98", "#0E6470", "#7B4A86") + minaret(x + 40, y, 11, 72, "#7B4A86", "#1D9A98") + f'<path d="M{x-8} {y}v-16c0-6 5-7 8-11 3 4 8 5 8 11v16z" fill="#FFC55E"/>'
    x, y = side(9, 14); b += camel(x, y, .8, "#8A5A4A", "#54303A", "#C8372D")
    x, y = side(10, 0); b += f'<path d="M{x+4} {y-46}a26 26 0 1 0 18 42a22 22 0 1 1 -18 -42z" fill="#FFF0C4"/>'
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}">{b}</svg>'

def girih():
    """a seamless tile of eight-pointed stars and crosses, white lines"""
    s = 96; l = ""
    for x, y in ((0, 0), (s, 0), (0, s), (s, s), (s / 2, s / 2)):
        l += f'<path d="{star8(x, y, 31)}"/><circle cx="{x}" cy="{y}" r="9"/>'
    l += f'<path d="M31 0L{s-31} 0M0 31V{s-31}M31 {s}H{s-31}M{s} 31V{s-31}M22 22L{s/2-22} {s/2-22}M{s-22} 22L{s/2+22} {s/2-22}M22 {s-22}L{s/2-22} {s/2+22}M{s-22} {s-22}L{s/2+22} {s/2+22}"/>'
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {s} {s}"><g fill="none" stroke="#fff" stroke-width="1.600">{l}</g></svg>'

def icon():
    return f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024"><defs><linearGradient id="s" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#3A1B6B"/><stop offset=".38" stop-color="#C2456B"/><stop offset=".7" stop-color="#FF9C54"/></linearGradient><linearGradient id="g" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#FFF6CF"/><stop offset="1" stop-color="#FFC24D"/></linearGradient></defs><rect width="1024" height="1024" fill="url(#s)"/>
<path d="{star8(512, 392, 356)}" fill="#fff" opacity=".13" stroke="#fff" stroke-width="16" stroke-linejoin="round"/><path d="{star8(512, 392, 300)}" fill="url(#g)" stroke="url(#g)" stroke-width="26" stroke-linejoin="round"/>
<path d="M408 306C408 222 456 178 518 178C584 178 630 218 630 280C630 356 520 362 520 446" fill="none" stroke="#C8372D" stroke-width="74" stroke-linecap="round"/><circle cx="520" cy="534" r="43" fill="#C8372D"/>
<path d="M0 742C170 662 330 800 520 734S860 690 1024 752V1024H0Z" fill="#E5893F"/><path d="M0 742C170 662 330 800 520 734S860 690 1024 752V776C860 712 710 700 520 758S170 690 0 766Z" fill="#FFE3A6" opacity=".7"/>{camel(512, 966, 4.5, "#A85A28", "#6E3418")}<path d="M0 930C200 870 400 980 620 930S900 900 1024 936V1024H0Z" fill="#B84A3A"/></svg>'''

def make(name, svg, w, q=88):
    open(f"{OUT}/t.svg", "w").write(svg); subprocess.run(["rsvg-convert", "-w", str(w), f"{OUT}/t.svg", "-o", f"{OUT}/t.png"], check=True)
    im = Image.open(f"{OUT}/t.png"); im.save(f"{OUT}/{name}.webp", quality=q, method=6) if name != "AppIcon" else im.convert("RGB").save(f"{OUT}/AppIcon.png"); return im.size
for k in ART: make("b_" + k, badge(k), 480, 90)
print(make("hero", hero("sun"), 1290), make("night", hero("night"), 1290), make("road", road(), 1075, 84), make("girih", girih(), 288), make("AppIcon", icon(), 1024), make("camel", f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 120 104">{camel(60, 102, 1)}</svg>', 540), RH)
for f in ("t.svg", "t.png"): os.remove(f"{OUT}/{f}")
