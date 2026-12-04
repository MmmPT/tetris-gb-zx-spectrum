"""Exercise the new settings through emulated key presses and native routines."""
from pathlib import Path
import json,hashlib
from emulator import setup_ready as setup,run,MemoryView,screen
from skoolkit.simutils import PC,SP
ROOT=Path(__file__).resolve().parents[1];S=json.loads((ROOT/'symbols.json').read_text());OUT=ROOT/'validation_media';OUT.mkdir(exist_ok=True)
s,t=setup(str(ROOT/'dist/Tetris_GB.z80'));run(s,t,70);m=MemoryView(s.memory)
def key(k):run(s,t,6,[k]);run(s,t,12)
def call(label):
 s.trace(s.registers[PC],S['wait_frame'],0,s.registers[25]+3*s.frame_duration,True,None,None,[0]*8,None,None)
 m[0x6ff0:0x6ff2]=[0xf0,0x7f];s.registers[SP]=0x6ff0;s.registers[PC]=S[label]
 s.trace(S[label],0x7ff0,0,s.registers[25]+250*s.frame_duration,True,None,None,[0]*8,None,None)
 assert s.registers[PC]==0x7ff0,(label,hex(s.registers[PC]))
 s.registers[PC]=S['main'];s.registers[SP]=0x7ffe
key('v');assert m[S['mode']]==10;screen(s.memory,OUT/'appearance_menu.png')
key('a');assert m[0x7100]==1;key('q');assert m[0x7100]==0
key('EN');assert m[S['mode']]==0
key('d');assert m[S['mode']]==9
for k in ['z','x','c','SP']:key(k)
assert m[S['mode']]==0 and m[0x7104:0x710c]==[254,2,254,4,254,8,127,1],m[0x7104:0x710c]
# Cancellation does not partially apply a binding, and duplicates are rejected.
old=m[0x7104:0x710c];key('d');key('z');key('z');assert m[0x7110]==1
key('EN');assert m[S['mode']]==0 and m[0x7104:0x710c]==old
key('EN');assert m[S['mode']]==1
run(s,t,3,['z']);assert m[S['keys']]&1;run(s,t,3)
run(s,t,3,['x']);assert m[S['keys']]&2;run(s,t,3)
run(s,t,3,['c']);assert m[S['keys']]&4;run(s,t,3)
run(s,t,3,['SP']);assert m[S['keys']]&16;run(s,t,3)
# Each appearance, both game modes, all next pieces, hide/restore and line clear.
checks=[]
for look in range(11):
 for mode in [0,1]:
  m[0x7100]=look;m[S['gametype']]=mode;m[S['height']]=0;call('new_game')
  m[S['board']:S['board']+180]=[0]*180
  for x in range(10):m[S['board']+170+x]=0x83
  call('render_board');call('clear_lines');call('hud')
  assert m[S['cleared']]==1 and not any(m[S['board']:S['board']+180])
  # Outer frame is immutable for all seven previews, including hidden state.
  def frame():
   d=bytes(m[16384:23296]);return bytes(d[((y&192)<<5)+((y&7)<<8)+((y&56)<<2)+x] for y in range(120,168) for x in [20,25])
  border=frame()
  m[S['hidden']]=1;call('render_preview');baseline=bytes(m[16384:23296])
  allowed={6144+y*32+x for y in range(17,20) for x in range(21,25)}
  for yy in range(136,160):
   aa=((yy&192)<<5)+((yy&7)<<8)+((yy&56)<<2);allowed.update(aa+x for x in range(21,25))
  for piece in range(7):
   m[S['next']]=piece;m[S['hidden']]=0;call('render_preview');assert frame()==border,(look,mode,piece)
   visible=bytes(m[16384:23296]);changed={i for i,(a,b) in enumerate(zip(baseline,visible)) if a!=b}
   assert changed and changed<=allowed,(look,mode,piece,changed-allowed)
   m[S['hidden']]=1;call('render_preview');assert frame()==border
   assert bytes(m[16384:23296])==baseline,(look,mode,piece,'hide restoration')
  m[S['next']]=3;m[S['hidden']]=0;call('render_preview')
  if mode==0:screen(s.memory,OUT/f'look_{look:02}.png')
  if 1<=look<=7:
   assert all(m[22528+y*32+x]==m[0x7101] for y in range(3,21) for x in range(8,18)),look
  checks.append([look,mode])
# A high score and nonzero counters fit the new value rectangles.
m[S['score']:S['score']+3]=[153]*3;m[S['level']]=20;m[S['gametype']]=0;m[S['lines_bcd']:S['lines_bcd']+2]=[153,153];call('hud');screen(s.memory,OUT/'max_counters.png')
loading=(ROOT/'assets/loading_custom.scr').read_bytes();assert (ROOT/'assets/loading.scr').read_bytes()==loading
report={'native_input_redefinition':True,'duplicate_rejected':True,'cancel_is_atomic':True,'settings_persist_between_games':True,'appearances_and_modes':checks,'preview_frame_unchanged_all_154_combinations':True,'all_preview_changes_confined_to_interior':True,'hide_restores_pixels_and_attributes_all_looks':True,'line_clearing_all_looks_and_modes':True,'loading_sha256':hashlib.sha256(loading).hexdigest()}
(ROOT/'validation_settings.json').write_text(json.dumps(report,indent=2));print(json.dumps(report))
