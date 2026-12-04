from pathlib import Path
import json
from skoolkit.snapshot import Snapshot
from emulator import setup,run,MemoryView
ROOT=Path(__file__).resolve().parents[1]
loading=(ROOT/'assets/loading.scr').read_bytes()
raw=(ROOT/'dist/Tetris_GB.tap').read_bytes();blocks=[];pos=0
while pos<len(raw):
 size=int.from_bytes(raw[pos:pos+2],'little');pos+=2;block=raw[pos:pos+size];pos+=size
 assert len(block)==size
 parity=0
 for b in block:parity^=b
 assert parity==0
 blocks.append(block)
assert blocks[3][1:-1]==loading
assert int.from_bytes(blocks[2][14:16],'little')==16384
snap=Snapshot.get(str(ROOT/'dist/Tetris_GB.z80'))
assert bytes(snap.ram()[:6912])==loading
s,t=setup(str(ROOT/'dist/Tetris_GB.z80'));run(s,t,300)
S=json.loads((ROOT/'symbols.json').read_text())
assert bytes(MemoryView(s.memory)[16384:23296])==loading
assert not any(t.ay[8:11]),'Loading wait must stay silent'
run(s,t,30,['EN'])
assert bytes(MemoryView(s.memory)[16384:23296])==loading,'Wait for key release'
run(s,t,30)
assert bytes(MemoryView(s.memory)[16384:23296])!=loading
assert s.memory[S['mode']]==0,'Loading confirmation must not start a game'
run(s,t,3,['EN']);run(s,t,30)
assert s.memory[S['mode']]==1
report={'screen_bytes':len(loading),'valid_tape_checksums':True,'loading_screen_embedded_at_16384':True,'loading_waits_300_frames_unchanged':True,'loading_wait_is_silent':True,'fresh_key_and_release_required':True,'confirmation_does_not_start_game':True,'menu_then_start':True}
(ROOT/'validation_loading.json').write_text(json.dumps(report,indent=2));print(json.dumps(report,indent=2))
