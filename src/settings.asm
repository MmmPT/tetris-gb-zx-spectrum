; Persistent session settings live outside the records scratch buffers.
settings_init:
 LD HL,@default_keys
 LD DE,$7104
 LD BC,8
 LDIR
 RET
; Four independent active-low keyboard bindings: row selector, key mask.
read_bound_keys:
 LD IX,$7104
 LD A,(@mode)
 CP 1
 JR Z,@bound_ready
 CP 2
 JR Z,@bound_ready
 CP 6
 JR Z,@bound_ready
 LD IX,@default_keys
bound_ready:
 LD B,4
 LD E,1
bound_loop:
 PUSH BC
 LD B,(IX+0)
 LD C,$FE
 IN A,(C)
 AND (IX+1)
 JR NZ,@bound_next
 LD A,D
 OR E
 LD D,A
bound_next:
 SLA E
 LD A,E
 CP 8
 JR NZ,@bound_advance
 SLA E
bound_advance:
 INC IX
 INC IX
 POP BC
 DJNZ @bound_loop
 RET
default_keys:
 DB $DF,2,$DF,1,$FD,1,$FB,1
settings_menu:
 LD A,$FD
 IN A,($FE)
 AND 4
 LD B,A
 LD A,($7102)
 LD ($7102),A
 CP B
 LD A,B
 LD ($7102),A
 JR Z,@settings_look
 OR A
 CALL Z,@open_bindings
settings_look:
 LD A,(@mode)
 OR A
 RET NZ
 LD A,$FE
 IN A,($FE)
 AND 16
 LD B,A
 LD A,($7103)
 CP B
 LD A,B
 LD ($7103),A
 RET Z
 OR A
 JP Z,@open_looks
 RET
open_looks:
 CALL @clear_settings
 LD A,10
 LD (@mode),A
 LD HL,@look_title
 LD B,2
 LD C,7
 CALL @print_text
 LD HL,@look_hint
 LD B,20
 LD C,5
 CALL @print_text
 LD A,0
 LD ($7116),A
look_list:
 LD A,($7116)
 CALL @appearance_name
 LD A,($7116)
 ADD A,5
 LD B,A
 LD C,7
 CALL @print_text
 LD A,($7116)
 INC A
 LD ($7116),A
 CP 11
 JR C,@look_list
 JP @look_cursor
look_input:
 LD A,(@edge)
 BIT 5,A
 JP NZ,@settings_return_menu
 BIT 2,A
 CALL NZ,@look_next
 LD A,(@edge)
 BIT 4,A
 CALL NZ,@look_previous
 JP @main
look_next:
 LD A,($7100)
 INC A
 CP 11
 JR C,@look_set
 XOR A
look_set:
 LD ($7100),A
 JP @look_cursor
look_previous:
 LD A,($7100)
 OR A
 JR NZ,@look_dec
 LD A,11
look_dec:
 DEC A
 JR @look_set
look_cursor:
 LD B,5
 LD C,5
 LD A,47
 LD D,11
look_erase:
 CALL @draw_tile
 INC B
 DEC D
 JR NZ,@look_erase
 LD A,($7100)
 ADD A,5
 LD B,A
 LD A,36
 JP @draw_tile
appearance_name:
 LD L,A
 LD H,0
 LD D,H
 LD E,L
 ADD HL,HL
 ADD HL,HL
 ADD HL,HL
 ADD HL,DE
 ADD HL,HL
 ADD HL,DE
 LD DE,@appearance_names
 ADD HL,DE
 RET
open_bindings:
 LD HL,$7104
 LD DE,$7118
 LD BC,8
 LDIR
 XOR A
 LD ($7110),A
 LD A,1
 LD ($7113),A
 JP @binding_screen
binding_screen:
 CALL @clear_settings
 LD A,9
 LD (@mode),A
 LD HL,@bind_title
 LD B,3
 LD C,7
 CALL @print_text
 LD HL,@bind_hint
 LD B,19
 LD C,3
 CALL @print_text
 LD HL,@bind_press
 LD B,8
 LD C,7
 CALL @print_text
 LD A,($7110)
 ADD A,A
 LD L,A
 LD H,0
 LD DE,@binding_labels
 ADD HL,DE
 LD E,(HL)
 INC HL
 LD D,(HL)
 EX DE,HL
 LD B,10
 LD C,10
 JP @print_text
bind_input:
 LD A,0
 IN A,($FE)
 AND 31
 CP 31
 JR NZ,@binding_pressed
 XOR A
 LD ($7113),A
 JP @main
binding_pressed:
 LD A,($7113)
 OR A
 JP NZ,@main
 LD A,1
 LD ($7113),A
 LD A,$BF
 IN A,($FE)
 BIT 0,A
 JP Z,@settings_return_menu
 CALL @scan_binding
 JP C,@main
 ; Reject duplicates in the already selected part of the temporary table.
 LD A,($7110)
 LD B,A
 OR A
 JR Z,@binding_accept
 LD HL,$7118
binding_duplicate:
 LD A,(HL)
 INC HL
 CP D
 JR NZ,@binding_not_same
 LD A,(HL)
 CP E
 JR Z,@binding_reject
binding_not_same:
 INC HL
 DJNZ @binding_duplicate
binding_accept:
 LD A,($7110)
 ADD A,A
 LD L,A
 LD H,0
 LD BC,$7118
 ADD HL,BC
 LD (HL),D
 INC HL
 LD (HL),E
 LD A,($7110)
 INC A
 LD ($7110),A
 CP 4
 JR NC,@binding_complete
 CALL @binding_screen
 JP @main
binding_complete:
 LD HL,$7118
 LD DE,$7104
 LD BC,8
 LDIR
 LD A,1
 CALL @request_sfx
 JP @settings_return_menu
binding_reject:
 LD HL,@duplicate_text
 LD B,14
 LD C,5
 CALL @print_text
 JP @main
; Accept exactly one key. Shift, Enter, M, N, H, Y and 1 retain global functions.
scan_binding:
 LD HL,@keyboard_rows
 LD B,8
 LD D,0
scan_binding_row:
 LD A,(HL)
 INC HL
 PUSH BC
 LD C,$FE
 LD B,A
 IN A,(C)
 CPL
 AND 31
 JR Z,@scan_binding_empty
 LD C,A
 DEC A
 AND C
 JR NZ,@scan_binding_bad
 LD A,D
 OR A
 JR NZ,@scan_binding_bad
 LD D,B
 LD E,C
scan_binding_empty:
 POP BC
 DJNZ @scan_binding_row
 LD A,D
 OR A
 JR Z,@scan_binding_fail
 CP $FE
 JR NZ,@binding_no_caps
 LD A,E
 CP 1
 JR Z,@scan_binding_fail
binding_no_caps:
 LD A,D
 CP $F7
 JR NZ,@binding_no_one
 LD A,E
 CP 1
 JR Z,@scan_binding_fail
binding_no_one:
 LD A,D
 CP $BF
 JR NZ,@binding_no_enter
 LD A,E
 CP 1
 JR Z,@scan_binding_fail
binding_no_enter:
 LD A,D
 CP $BF
 JR Z,@binding_check_h_y
 CP $DF
 JR NZ,@binding_no_h_y
binding_check_h_y:
 LD A,E
 CP 16
 JR Z,@scan_binding_fail
binding_no_h_y:
 LD A,D
 CP $7F
 JR NZ,@scan_binding_good
 LD A,E
 AND 14
 JR NZ,@scan_binding_fail
scan_binding_good:
 OR A
 RET
scan_binding_bad:
 POP BC
scan_binding_fail:
 SCF
 RET
settings_return_menu:
 CALL @show_menu
 JP @main
keyboard_rows:
 DB $FE,$FD,$FB,$F7,$EF,$DF,$BF,$7F
binding_labels:
 DW @bind_left,@bind_right,@bind_down,@bind_rotate
bind_left:
 DB 21,14,15,29,254
bind_right:
 DB 27,18,16,17,29,254
bind_down:
 DB 13,27,24,25,254
bind_rotate:
 DB 27,24,29,10,29,14,254
bind_title:
 DB 27,14,13,14,15,18,23,14,47,20,14,34,28,254
bind_hint:
 DB 14,23,29,14,27,47,29,24,47,12,10,23,12,14,21,254
look_title:
 DB 10,25,25,14,10,27,10,23,12,14,254
look_hint:
 DB 26,47,10,47,28,14,21,14,12,29,47,14,23,29,14,27,47,24,20,254
duplicate_text:
 DB 20,14,34,47,10,21,27,14,10,13,34,47,30,28,14,13,254

clear_settings:
 CALL @clear_ui
 LD HL,$5800
 LD DE,$5801
 LD BC,767
 LD (HL),7
 LDIR
 RET

bind_press:
 DB 25,27,14,28,28,47,10,47,20,14,34,254

; Keep the exact supplied loading image visible until a fresh key/fire press.
; Release gates stop the tape-loader key and confirmation from starting a game.
wait_loading_key:
 CALL @wait_frame
 CALL @loading_key_state
 JR NZ,@wait_loading_key
loading_wait_press:
 CALL @wait_frame
 CALL @loading_key_state
 JR Z,@loading_wait_press
loading_wait_release:
 CALL @wait_frame
 CALL @loading_key_state
 JR NZ,@loading_wait_release
 RET
loading_key_state:
 XOR A
 IN A,($FE)
 AND 31
 CP 31
 JR Z,@loading_check_fire
 LD A,1
 OR A
 RET
loading_check_fire:
 LD D,0
 CALL @read_kempston
 LD A,D
 AND 32
 RET
