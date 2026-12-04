"""Preserve reviewed native HUD/menu assets when regenerating Game Boy assets.

The .scr inputs are authoritative 256x192 Spectrum bitmaps with attributes.
Theme binary deltas and their original-game references are listed in
assets/appearance_manifest.json. loading_custom.scr is embedded verbatim.
"""
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
def compress(data):
 out=bytearray();i=0
 def repeat(i):
  n=1
  while i+n<len(data) and n<128 and data[i+n]==data[i]:n+=1
  return n
 while i<len(data):
  n=repeat(i)
  if n>=3:out.extend([128+n-1,data[i]]);i+=n
  else:
   start=i;i+=n
   while i<len(data) and i-start<125 and repeat(i)<3:i+=repeat(i)
   out.append(i-start);out.extend(data[start:i])
 out.append(0);return out

def build():
 a=ROOT/'assets'
 for source,name in [('refined_game.scr','game_a'),('menu_settings.scr','menu')]:
  data=(a/source).read_bytes()
  assert len(data)==6912
  (a/(name+'.scr')).write_bytes(data)
  (a/(name+'.rle')).write_bytes(compress(data))
if __name__=='__main__':build()
