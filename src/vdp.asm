vdp_init:
            ld hl, blank_pattern
            ld de, PATTERN_TABLE + (BG_TILE_A * 8)
            ld bc, 8
            call LDIRVM

            ld hl, checker_pattern
            ld de, PATTERN_TABLE + (BG_TILE_B * 8)
            ld bc, 8
            call LDIRVM

            ld hl, marker_pattern
            ld de, PATTERN_TABLE + (MARKER_TILE * 8)
            ld bc, 8
            call LDIRVM

            ld hl, sprite_pattern
            ld de, SPRITE_PTN_TABLE + (SPRITE_PATTERN * 8)
            ld bc, 8
            call LDIRVM

            ld hl, sprite_pattern_trigger
            ld de, SPRITE_PTN_TABLE + (SPRITE_PATTERN_TRIGGER * 8)
            ld bc, 8
            call LDIRVM

            ld hl, RAM_SAT_SHADOW
            ld de, SPRITE_ATTR_TABLE
            ld bc, 5
            call LDIRVM

            call vdp_fill_background
            ret

vdp_fill_background:
            ld hl, checkerboard_map
            ld de, NAME_TABLE
            ld bc, SCREEN_COLUMNS * SCREEN_ROWS
            call LDIRVM

            ld a, $F1
            ld hl, COLOR_TABLE
            ld bc, 1
            call FILVRM
            ld a, $81
            ld hl, COLOR_TABLE + 1
            ld bc, 1
            call FILVRM
            ret

render_frame:
            call update_sprite_shadow
            ld hl, RAM_SAT_SHADOW
            ld de, SPRITE_ATTR_TABLE
            ld bc, 5
            call LDIRVM
            ret

update_sprite_shadow:
            ld a, (RAM_PLAYER_Y)
            ld (RAM_SAT_SHADOW + 0), a
            ld a, (RAM_PLAYER_X)
            call apply_action_x_offset
            ld (RAM_SAT_SHADOW + 1), a
            ld a, (RAM_PLAYER_ACTION)
            call lookup_action_pattern
            ld (RAM_SAT_SHADOW + 2), a
            ld a, (RAM_PLAYER_ACTION)
            call lookup_action_color
            ld (RAM_SAT_SHADOW + 3), a
            ld a, 208
            ld (RAM_SAT_SHADOW + 4), a
            ret

apply_action_x_offset:
            push bc
            ld b, a
            ld a, (RAM_PLAYER_ACTION)
            cp PLAYER_ACTION_TRIGGER
            jr nz, apply_action_x_offset_restore
            ld a, (RAM_PLAYER_FACING)
            or a
            ld a, b
            jr z, apply_action_x_offset_left
            add a, 4
            jr apply_action_x_offset_done
apply_action_x_offset_left:
            sub 4
            jr apply_action_x_offset_done
apply_action_x_offset_restore:
            ld a, b
apply_action_x_offset_done:
            pop bc
            ret

lookup_action_pattern:
            ld a, (RAM_PLAYER_ACTION)
            cp PLAYER_ACTION_TRIGGER
            ld a, SPRITE_PATTERN
            ret nz
            ld a, SPRITE_PATTERN_TRIGGER
            ret

lookup_action_color:
            ld hl, player_action_colors
            ld e, a
            ld d, 0
            add hl, de
            ld a, (hl)
            ret

compute_name_address:
            ld a, (RAM_PLAYER_Y)
            srl a
            srl a
            srl a
            ld l, a
            ld h, 0
            ld d, h
            ld e, l
            add hl, hl
            add hl, de

            ld a, (RAM_PLAYER_X)
            srl a
            srl a
            srl a
            ld e, a
            ld d, 0
            add hl, de

            ld de, NAME_TABLE
            add hl, de
            ret

blank_pattern:
            DB %00000000
            DB %00000000
            DB %00000000
            DB %00000000
            DB %00000000
            DB %00000000
            DB %00000000
            DB %00000000

marker_pattern:
            DB %00111100
            DB %01111110
            DB %11111111
            DB %11111111
            DB %11111111
            DB %11111111
            DB %01111110
            DB %00111100

sprite_pattern:
            DB %00011000
            DB %00111100
            DB %01111110
            DB %11011011
            DB %11111111
            DB %01111110
            DB %00100100
            DB %01000010

sprite_pattern_trigger:
            DB %00011000
            DB %01111110
            DB %11111111
            DB %11111111
            DB %11111111
            DB %01111110
            DB %01011010
            DB %10100101

checkerboard_map:
            DUP SCREEN_COLUMNS * SCREEN_ROWS
                DB (((($ - checkerboard_map) / SCREEN_COLUMNS) + (($ - checkerboard_map) & (SCREEN_COLUMNS - 1))) & 1)
            EDUP

checker_pattern:
            DB %11111111
            DB %11111111
            DB %11111111
            DB %11111111
            DB %11111111
            DB %11111111
            DB %11111111
            DB %11111111

player_action_colors:
            DB $0F ; idle
            DB $06 ; move
            DB $0C ; up
            DB $0A ; down
            DB $08 ; trigger
