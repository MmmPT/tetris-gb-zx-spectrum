apply_appearance:
 LD HL,@tiles_colour
 LD A,($7100)
 OR A
 JR Z,@appearance_tiles
 CP 8
 JR NC,@appearance_tiles
 LD HL,@tiles_mono
appearance_tiles:
 LD DE,@tiles+1024
 LD BC,128
 LDIR
 LD A,($7100)
 CP 8
 JR C,@appearance_monochrome
 SUB 8
 ADD A,A
 LD L,A
 LD H,0
 LD DE,@theme_table
 ADD HL,DE
 LD E,(HL)
 INC HL
 LD D,(HL)
 EX DE,HL
appearance_patch:
 LD E,(HL)
 INC HL
 LD D,(HL)
 INC HL
 LD A,D
 OR E
 RET Z
 LD C,(HL)
 INC HL
 LD B,0
 LDIR
 JR @appearance_patch
appearance_monochrome:
 OR A
 RET Z
 DEC A
 LD L,A
 LD H,0
 LD DE,@mono_attributes
 ADD HL,DE
 LD A,(HL)
 LD ($7101),A
 LD D,A
 LD HL,$5866
 LD B,18
mono_board_row:
 PUSH BC
 LD B,13
mono_board_attr:
 LD (HL),D
 INC HL
 DJNZ @mono_board_attr
 LD BC,19
 ADD HL,BC
 POP BC
 DJNZ @mono_board_row
 LD HL,$5874
 LD B,18
 LD E,0
mono_panel_row:
 PUSH BC
 LD A,E
 CP 3
 JR Z,@mono_panel_skip
 CP 7
 JR Z,@mono_panel_skip
 CP 11
 JR Z,@mono_panel_skip
 LD B,6
mono_panel_attr:
 LD (HL),D
 INC HL
 DJNZ @mono_panel_attr
 LD BC,26
 JR @mono_panel_add
mono_panel_skip:
 LD BC,32
mono_panel_add:
 ADD HL,BC
 INC E
 POP BC
 DJNZ @mono_panel_row
 RET
mono_game_attribute:
 LD A,($7100)
 OR A
 JR Z,@normal_game_attribute
 CP 8
 JR NC,@normal_game_attribute
 LD A,($7101)
 RET
normal_game_attribute:
 LD A,56
 RET
look_flash_attribute:
 PUSH BC
 LD B,A
 LD A,($7100)
 OR A
 JR Z,@look_flash_original
 CP 8
 JR NC,@look_flash_original
 LD A,(@flash)
 OR A
 LD A,($7101)
 JR Z,@look_flash_return
 LD B,A
 RRCA
 RRCA
 RRCA
 AND 7
 OR B
 JR @look_flash_return
look_flash_original:
 LD A,B
look_flash_return:
 POP BC
 RET
; A byte-aligned font source can be positioned on any native pixel.
; HL=rows, C=height, D=pixel y, E=pixel x. Preserve caller registers.
pixel_blit:
 PUSH AF
 PUSH BC
 PUSH DE
 PUSH HL
 PUSH IX
 PUSH HL
 LD A,E
 AND 7
 LD ($7120),A
 CALL @pixel_address
 POP IX
 LD B,C
pixel_blit_row:
 LD D,(IX+0)
 LD E,0
 LD A,($7120)
 OR A
 JR Z,@pixel_blit_shifted
 LD C,A
pixel_blit_shift:
 SRL D
 RR E
 DEC C
 JR NZ,@pixel_blit_shift
pixel_blit_shifted:
 LD A,(HL)
 OR D
 LD (HL),A
 INC L
 LD A,(HL)
 OR E
 LD (HL),A
 DEC L
 CALL @pixel_next_row
 INC IX
 DJNZ @pixel_blit_row
 POP IX
 POP HL
 POP DE
 POP BC
 POP AF
 RET
pixel_address:
 LD A,D
 AND 7
 OR $40
 LD H,A
 LD A,D
 AND $C0
 RRCA
 RRCA
 RRCA
 OR H
 LD H,A
 LD A,D
 AND $38
 RLCA
 RLCA
 LD L,A
 LD A,E
 SRL A
 SRL A
 SRL A
 OR L
 LD L,A
 RET
pixel_next_row:
 INC H
 LD A,H
 AND 7
 RET NZ
 LD A,L
 ADD A,32
 LD L,A
 RET C
 LD A,H
 SUB 8
 LD H,A
 RET
hud_refined:
 LD D,38
 CALL @hud_clear_value
 LD D,70
 CALL @hud_clear_value
 LD D,102
 CALL @hud_clear_value
 LD D,38
 LD E,167
 LD A,(@score+2)
 CALL @hud_pair
 LD A,(@score+1)
 CALL @hud_pair
 LD A,(@score)
 CALL @hud_pair
 LD D,70
 LD E,179
 LD A,(@level)
 CALL @hud_number
 LD D,102
 LD E,173
 LD A,(@gametype)
 OR A
 JR NZ,@hud_remaining
 LD A,(@lines_bcd+1)
 CALL @hud_pair
 LD A,(@lines_bcd)
 CALL @hud_pair
 JR @hud_finish
hud_remaining:
 XOR A
 CALL @hud_pair
 LD A,(@remaining)
 CALL @hud_number
hud_finish:
 LD A,(@mode)
 CP 4
 JP Z,@success
 RET
hud_clear_value:
 PUSH DE
 LD E,160
 CALL @pixel_address
 LD B,7
hud_clear_row:
 PUSH HL
 LD (HL),64
 INC HL
 LD (HL),0
 INC HL
 LD (HL),0
 INC HL
 LD (HL),0
 INC HL
 LD (HL),0
 INC HL
 LD (HL),2
 POP HL
 CALL @pixel_next_row
 DJNZ @hud_clear_row
 POP DE
 RET
hud_number:
 LD B,0
hud_number_tens:
 CP 10
 JR C,@hud_number_ready
 SUB 10
 INC B
 JR @hud_number_tens
hud_number_ready:
 LD C,A
 LD A,B
 CALL @hud_digit
 LD A,C
 JP @hud_digit
hud_pair:
 PUSH AF
 RRCA
 RRCA
 RRCA
 RRCA
 AND 15
 CALL @hud_digit
 POP AF
 AND 15
hud_digit:
 PUSH AF
 PUSH BC
 PUSH HL
 LD L,A
 LD H,0
 ADD HL,HL
 ADD HL,HL
 ADD HL,HL
 LD B,0
 LD C,A
 OR A
 SBC HL,BC
 LD BC,@hud_font
 ADD HL,BC
 LD C,7
 CALL @pixel_blit
 POP HL
 POP BC
 POP AF
 INC E
 INC E
 INC E
 INC E
 INC E
 INC E
 RET
render_preview_refined:
 LD HL,$50B5
 ; Bitmap rows 136..159, columns 21..24; preserve all frame pixels.
 LD D,136
preview_clean_row:
 LD E,168
 CALL @pixel_address
 LD B,4
preview_clean_byte:
 LD (HL),0
 INC HL
 DJNZ @preview_clean_byte
 INC D
 LD A,D
 CP 160
 JR C,@preview_clean_row
 LD A,($7100)
 OR A
 JR Z,@preview_clear_colour_attr
 CP 8
 JR NC,@preview_clear_colour_attr
 LD A,($7101)
 JR @preview_clear_attr_ready
preview_clear_colour_attr:
 LD A,7
preview_clear_attr_ready:
 CALL @preview_set_attributes
 LD A,(@hidden)
 OR A
 RET NZ
 LD A,($7100)
 OR A
 JR Z,@preview_colour
 CP 8
 JR C,@preview_pattern
preview_colour:
 LD A,(@next)
 LD L,A
 LD H,0
 LD DE,@preview_inks
 ADD HL,DE
 LD A,(HL)
 OR 64
 CALL @preview_set_attributes
preview_pattern:
 LD A,(@piece)
 PUSH AF
 LD A,(@next)
 LD (@piece),A
 XOR A
 LD (@cr),A
 CALL @shape_pointer
 POP AF
 LD (@piece),A
 LD A,(@next)
 ADD A,A
 LD E,A
 LD D,0
 PUSH HL
 LD HL,@preview_origins
 ADD HL,DE
 LD E,(HL)
 INC HL
 LD D,(HL)
 LD ($7122),DE
 POP HL
 LD B,4
preview_refined_cell:
 PUSH BC
 LD A,(HL)
 INC HL
 ADD A,A
 ADD A,A
 ADD A,A
 LD E,A
 LD A,($7122)
 ADD A,E
 LD E,A
 LD A,(HL)
 INC HL
 ADD A,A
 ADD A,A
 ADD A,A
 LD D,A
 LD A,($7123)
 ADD A,D
 LD D,A
 LD A,(HL)
 INC HL
 PUSH HL
 LD L,A
 LD H,0
 ADD HL,HL
 ADD HL,HL
 ADD HL,HL
 LD BC,@tiles
 ADD HL,BC
 LD A,($7100)
 OR A
 JR Z,@preview_solid
 CP 8
 JR C,@preview_blit
preview_solid:
 LD HL,@preview_block
preview_blit:
 LD C,8
 CALL @pixel_blit
 POP HL
 POP BC
 DJNZ @preview_refined_cell
 RET
preview_origins:
 DB 172,124,172,124,168,128,168,124,172,124,172,124,172,132
preview_inks:
 DB 7,1,5,6,2,4,3
preview_block:
 DB 0,126,126,126,126,126,126,0
mono_attributes:
 DB 32,56,48,40,24,120,16
theme_table:
 DW @theme_miner,@theme_willy,@theme_wulf
theme_miner:
 INCBIN theme_Manic_Miner.bin
theme_willy:
 INCBIN theme_Jet_Set_Willy.bin
theme_wulf:
 INCBIN theme_Sabre_Wulf.bin
tiles_mono:
 INCBIN tiles_mono.bin
tiles_colour:
 INCBIN tiles_colour.bin
hud_font:
 INCBIN hud_font.bin
appearance_names:
 INCBIN appearance_names.bin

preview_set_attributes:
 LD HL,$5A35
 LD B,3
preview_attribute_row:
 PUSH BC
 LD B,4
preview_attribute_cell:
 LD (HL),A
 INC HL
 DJNZ @preview_attribute_cell
 LD DE,28
 ADD HL,DE
 POP BC
 DJNZ @preview_attribute_row
 RET
