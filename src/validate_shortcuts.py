"""Exercise H pause/resume and Y menu return through actual keyboard input."""
from pathlib import Path
import json
from emulator import setup_ready,run,MemoryView
ROOT=Path(__file__).resolve().parents[1];S=json.loads((ROOT/'symbols.json').read_text())
s,t=setup_ready(str(ROOT/'dist/Tetris_GB.z80'));m=MemoryView(s.memory)
def key(k):run(s,t,5,[k]);run(s,t,16)
for look in range(11):
 m[0x7100]=look;key('EN');assert m[S['mode']]==1
 run(s,t,5,['h']);assert m[S['mode']]==2
 before=m[S['py']];run(s,t,100,['h']);assert m[S['mode']]==2 and m[S['py']]==before
 run(s,t,5);key('h');assert m[S['mode']]==1
 key('y');assert m[S['mode']]==0 and m[0x7100]==look
 key('EN');assert m[S['mode']]==1
 key('h');assert m[S['mode']]==2
 key('y');assert m[S['mode']]==0 and m[0x7100]==look
height=m[S['height']];key('h');assert m[S['height']]==(height+1)%6
key('y');assert m[S['mode']]==0
key('d');assert m[S['mode']]==9
for k in ['h','y']:key(k);assert m[0x7110]==0
key('EN');assert m[S['mode']]==0
report={'H_pauses_and_resumes_all_11_looks':True,'holding_H_does_not_repeat':True,'Y_returns_from_play_and_pause_all_11_looks':True,'appearance_preserved':True,'menu_H_height_preserved':True,'H_Y_reserved_in_redefinition':True}
(ROOT/'validation_shortcuts.json').write_text(json.dumps(report,indent=2));print(json.dumps(report))
