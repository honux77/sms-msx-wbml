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

            ld hl, attack_pattern
            ld de, SPRITE_PTN_TABLE + (SPRITE_PATTERN_ATTACK * 8)
            ld bc, 8
            call LDIRVM

            ld hl, enemy_pattern
            ld de, SPRITE_PTN_TABLE + (SPRITE_PATTERN_ENEMY * 8)
            ld bc, 8
            call LDIRVM

            ld hl, RAM_SAT_SHADOW
            ld de, SPRITE_ATTR_TABLE
            ld bc, 13
            call LDIRVM

            call vdp_fill_background
            ret

vdp_fill_background:
            ld hl, (RAM_STAGE_NAME_PTR)
            ld de, NAME_TABLE
            ld bc, SCREEN_COLUMNS * SCREEN_ROWS
            call LDIRVM

            ld a, $11
            ld hl, COLOR_TABLE
            ld bc, 32
            call FILVRM
            ld a, $F4
            ld hl, COLOR_TABLE + 1
            ld bc, 1
            call FILVRM
            ld a, $E1
            ld hl, COLOR_TABLE + 2
            ld bc, 1
            call FILVRM
            ret

render_frame:
            call update_sprite_shadow
            ld hl, RAM_SAT_SHADOW
            ld de, SPRITE_ATTR_TABLE
            ld bc, 13
            call LDIRVM
            call render_debug_hud
            ret

update_sprite_shadow:
            ld hl, RAM_SAT_SHADOW

            ld a, (RAM_PLAYER_Y)
            ld (hl), a
            inc hl
            ld a, (RAM_PLAYER_X)
            call apply_action_x_offset
            ld (hl), a
            inc hl
            ld a, (RAM_PLAYER_ACTION)
            call lookup_action_pattern
            ld (hl), a
            inc hl
            ld a, (RAM_PLAYER_ACTION)
            push hl
            call lookup_action_color
            pop hl
            ld (hl), a
            inc hl

            ld a, (RAM_ATTACK_TIMER)
            or a
            jr z, update_enemy_sprite
            ld a, (RAM_ATTACK_Y)
            ld (hl), a
            inc hl
            ld a, (RAM_ATTACK_X)
            ld (hl), a
            inc hl
            ld a, SPRITE_PATTERN_ATTACK
            ld (hl), a
            inc hl
            ld a, $0B
            ld (hl), a
            inc hl

update_enemy_sprite:
            ld a, (RAM_ENEMY_ACTIVE)
            or a
            jr z, finish_sprite_shadow
            ld a, (RAM_ENEMY_Y)
            ld (hl), a
            inc hl
            ld a, (RAM_ENEMY_X)
            ld (hl), a
            inc hl
            ld a, SPRITE_PATTERN_ENEMY
            ld (hl), a
            inc hl
            ld a, $06
            ld (hl), a
            inc hl

finish_sprite_shadow:
            ld a, SPRITE_END_Y
            ld (hl), a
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
            ld b, a
            ld a, (RAM_PLAYER_INVULN)
            or a
            jr z, lookup_action_color_normal
            and $02
            jr z, lookup_action_color_normal
            ld a, $0F
            ret

lookup_action_color_normal:
            ld hl, player_action_colors
            ld a, b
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

render_debug_hud:
            ld hl, NAME_TABLE
            ld a, BG_TILE_A
            ld bc, SCREEN_COLUMNS * 2
            call FILVRM

            ld a, (RAM_TRIGGER_EDGE)
            and $01
            ld hl, NAME_TABLE + 0
            call write_debug_bar
            ld a, (RAM_ATTACK_TIMER)
            ld hl, NAME_TABLE + 4
            call write_debug_bar
            ld a, (RAM_ATTACK_ACTIVE)
            and $01
            ld hl, NAME_TABLE + 8
            call write_debug_bar
            ld a, (RAM_PLAYER_HP)
            ld hl, NAME_TABLE + 12
            call write_debug_bar
            ld a, (RAM_PLAYER_INVULN)
            ld hl, NAME_TABLE + 16
            call write_debug_bar
            ld a, (RAM_ENEMY_ACTIVE)
            and $01
            ld hl, NAME_TABLE + 20
            call write_debug_bar

            ld a, (RAM_SAT_SHADOW + 4)
            ld hl, NAME_TABLE + SCREEN_COLUMNS + 0
            call write_debug_bar
            ld a, (RAM_SAT_SHADOW + 5)
            ld hl, NAME_TABLE + SCREEN_COLUMNS + 6
            call write_debug_bar
            ld a, (RAM_SAT_SHADOW + 7)
            ld hl, NAME_TABLE + SCREEN_COLUMNS + 12
            call write_debug_bar
            ld a, (RAM_ENEMY_X)
            ld hl, NAME_TABLE + SCREEN_COLUMNS + 18
            call write_debug_bar
            ld a, (RAM_ENEMY_Y)
            ld hl, NAME_TABLE + SCREEN_COLUMNS + 24
            call write_debug_bar
            ret

write_debug_bar:
            and $03
            inc a
            ld b, a
debug_bar_loop:
            ld a, BG_TILE_B
            push bc
            push hl
            call WRTVRM
            pop hl
            pop bc
            inc hl
            djnz debug_bar_loop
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

attack_pattern:
            DB %11111100
            DB %11111100
            DB %11111100
            DB %11111100
            DB %11111100
            DB %11111100
            DB %11111100
            DB %00000000

enemy_pattern:
            DB %00111100
            DB %01111110
            DB %11000011
            DB %10111101
            DB %10100101
            DB %10111101
            DB %01111110
            DB %00111100

checker_pattern:
            DB %11111111
            DB %10000001
            DB %10111101
            DB %10100101
            DB %10100101
            DB %10111101
            DB %10000001
            DB %11111111

player_action_colors:
            DB $0F ; idle
            DB $06 ; move
            DB $0C ; up
            DB $0A ; down
            DB $08 ; trigger
            DB $05 ; land
