"""Builds logo.html and banner.html from house.svgfrag. Render with Chrome headless (see render step)."""
import pathlib

here = pathlib.Path(__file__).parent
house = (here / "house.svgfrag").read_text(encoding="utf-8")

HEAD = """<!doctype html><html><head><meta charset="utf-8">
<link href="https://fonts.googleapis.com/css2?family=Lilita+One&family=Nunito:wght@800;900&display=block" rel="stylesheet">
<style>html,body{margin:0;padding:0;background:#fff}svg{display:block}
.t{font-family:'Lilita One',sans-serif}.n{font-family:Nunito,sans-serif}</style></head><body>"""

def coin(cx, cy, r, letter=True):
    s = (f'<g stroke="#182230" stroke-linejoin="round">'
         f'<circle cx="{cx}" cy="{cy}" r="{r}" fill="#ffcf70" stroke-width="{max(3, r*0.14):.1f}"/>'
         f'<circle cx="{cx}" cy="{cy}" r="{r*0.74:.1f}" fill="none" stroke="#ff9f1c" stroke-width="{max(2, r*0.09):.1f}"/>')
    if letter:
        s += (f'<text x="{cx}" y="{cy + r*0.36:.1f}" text-anchor="middle" class="t" font-size="{r*1.05:.0f}" '
              f'fill="#182230" stroke="none">H</text>')
    return s + '</g>'

def tree(x, y, s=1.0):
    return (f'<g transform="translate({x},{y}) scale({s})" stroke="#182230" stroke-width="5" stroke-linejoin="round">'
            f'<rect x="-6" y="-10" width="12" height="34" rx="3" fill="#8a5a2b"/>'
            f'<circle cx="0" cy="-34" r="30" fill="#19b98a"/><circle cx="-10" cy="-44" r="9" fill="#3fd3a4" stroke="none"/></g>')

def sparkle(x, y, s):
    return (f'<path transform="translate({x},{y}) scale({s})" d="M0,-12 L3,-3 L12,0 L3,3 L0,12 L-3,3 L-12,0 L-3,-3 Z" '
            f'fill="#fffdf8" stroke="#182230" stroke-width="2.5" stroke-linejoin="round"/>')

logo = f"""{HEAD}
<svg width="400" height="400" viewBox="0 0 400 400" xmlns="http://www.w3.org/2000/svg">
<defs><linearGradient id="sky" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#bfe8de"/><stop offset="1" stop-color="#e9faf4"/></linearGradient></defs>
<rect width="400" height="400" fill="url(#sky)"/>
<circle cx="200" cy="200" r="168" fill="#fffdf8" opacity=".55"/>
<g transform="translate(-9,-22)">{house}</g>
{coin(292, 92, 40)}
{sparkle(118, 92, 1.1)}{sparkle(338, 168, .7)}
</svg></body></html>"""

banner = f"""{HEAD}
<svg width="1500" height="500" viewBox="0 0 1500 500" xmlns="http://www.w3.org/2000/svg">
<defs><linearGradient id="sky" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#bfe8de"/><stop offset="1" stop-color="#f3fbf8"/></linearGradient></defs>
<rect width="1500" height="500" fill="url(#sky)"/>
<g fill="#fffdf8" opacity=".85">
  <ellipse cx="640" cy="90" rx="70" ry="22"/><ellipse cx="690" cy="76" rx="44" ry="24"/>
  <ellipse cx="1330" cy="70" rx="80" ry="22"/><ellipse cx="1290" cy="58" rx="40" ry="20"/>
  <ellipse cx="420" cy="440" rx="90" ry="20"/>
</g>
<rect x="0" y="452" width="1500" height="48" fill="#19b98a"/>
<rect x="0" y="452" width="1500" height="6" fill="#182230"/>
{tree(860, 440, 1.1)}
<g transform="translate(1168,150) scale(.84)">{house}</g>
<g transform="translate(905,72) scale(1.12)">{house}</g>
{tree(1440, 445, .9)}
{coin(1395, 120, 46)}{coin(1185, 108, 28)}
{sparkle(1310, 175, 1)}{sparkle(1060, 60, .8)}
<text x="92" y="138" class="t" font-size="112" fill="#182230" stroke="#fffdf8" stroke-width="13" paint-order="stroke">Hold And Rent</text>
<text id="l2" x="92" y="250" class="t" font-size="112" fill="#182230" stroke="#fffdf8" stroke-width="13" paint-order="stroke">House</text>
<g id="pill" transform="translate(440,196)">
  <rect width="560" height="60" rx="30" fill="#ff9f1c" stroke="#182230" stroke-width="5"/>
  <text x="280" y="40" text-anchor="middle" class="n" font-size="27" font-weight="900" fill="#182230">Spend $HORNT. Every buy is burned.</text>
</g>
<text x="96" y="306" class="n" font-size="36" font-weight="900" fill="#182230">The landlord tycoon on Elysium <tspan fill="#0f7d5d">· rentedhouse.xyz</tspan></text>
</svg><script>document.fonts.ready.then(()=>{{const w=document.getElementById("l2").getComputedTextLength();document.getElementById("pill").setAttribute("transform",`translate(${{92+w+34}},196)`)}})</script></body></html>"""

(here / "logo.html").write_text(logo, encoding="utf-8")
(here / "banner.html").write_text(banner, encoding="utf-8")
print("ok")
