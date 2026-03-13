init_state:
            ld a, 0
            call GTSTCK
            ld (RAM_STICK), a
            ld a, 0
            call GTTRIG
            ld (RAM_TRIGGER), a
            ld (RAM_PREV_TRIGGER), a
            ld (RAM_TRIGGER_EDGE), a
            ld (RAM_FRAME_COUNTER), a
            ld (RAM_JUMP_BUTTON), a
            ld (RAM_PREV_JUMP), a
            ld (RAM_JUMP_EDGE), a
            ld (RAM_ATTACK_ACTIVE), a
            ld (RAM_ATTACK_TIMER), a
            ld (RAM_ATTACK_X), a
            ld (RAM_ATTACK_Y), a
            ld (RAM_ENEMY_ACTIVE), a
            ld (RAM_ENEMY_X), a
            ld (RAM_ENEMY_Y), a
            ld (RAM_ENEMY_DIR), a
            ld a, PLAYER_START_HP
            ld (RAM_PLAYER_HP), a
            xor a
            ld (RAM_PLAYER_INVULN), a
            ld (RAM_STAGE_RESET_TIMER), a
            ld (RAM_ENEMY_RESPAWN_TIMER), a
            ld (RAM_ENEMY_HP), a
            ld (RAM_ENEMY_HURT_TIMER), a
            ld (RAM_ENEMY2_ACTIVE), a
            ld (RAM_ENEMY2_X), a
            ld (RAM_ENEMY2_Y), a
            ld (RAM_ENEMY2_DIR), a
            ld (RAM_ENEMY2_RESPAWN_TIMER), a
            ld (RAM_ENEMY2_HP), a
            ld (RAM_ENEMY2_HURT_TIMER), a
            ld (RAM_STAGE_ID), a

            call stage_load_current
            ld a, (RAM_STAGE_SPAWN_X)
            ld (RAM_PLAYER_X), a
            ld a, (RAM_STAGE_SPAWN_Y)
            ld (RAM_PLAYER_Y), a
            call reset_stage_entities
            xor a
            ld (RAM_PLAYER_FACING), a
            ld (RAM_PLAYER_ACTION), a
            ld (RAM_PLAYER_TIMER), a
            ld (RAM_PLAYER_VY), a
            ld a, PLAYER_FLAG_GROUNDED
            ld (RAM_PLAYER_FLAGS), a

            ld hl, NAME_TABLE
            ld (RAM_PREV_VRAM_ADDR), hl

            ld hl, RAM_SAT_SHADOW
            ld a, (RAM_STAGE_SPAWN_Y)
            ld (hl), a
            inc hl
            ld a, (RAM_STAGE_SPAWN_X)
            ld (hl), a
            inc hl
            ld (hl), SPRITE_PATTERN
            inc hl
            ld (hl), SPRITE_COLOR
            inc hl
            ld (hl), SPRITE_HIDDEN_Y
            inc hl
            ld (hl), 0
            inc hl
            ld (hl), 0
            inc hl
            ld (hl), 0
            inc hl
            ld (hl), SPRITE_HIDDEN_Y
            inc hl
            ld (hl), 0
            inc hl
            ld (hl), 0
            inc hl
            ld (hl), 0
            inc hl
            ld (hl), SPRITE_HIDDEN_Y
            inc hl
            ld (hl), 0
            inc hl
            ld (hl), 0
            inc hl
            ld (hl), 0
            inc hl
            ld (hl), SPRITE_END_Y
            ret

stage_load_01:
            ld hl, stage01_name_table
            ld (RAM_STAGE_NAME_PTR), hl
            ld hl, stage01_collision_map
            ld (RAM_STAGE_COLL_PTR), hl
            ld a, stage01_spawn_x
            ld (RAM_STAGE_SPAWN_X), a
            ld a, stage01_spawn_y
            ld (RAM_STAGE_SPAWN_Y), a
            ret

stage_load_02:
            ld hl, stage02_name_table
            ld (RAM_STAGE_NAME_PTR), hl
            ld hl, stage02_collision_map
            ld (RAM_STAGE_COLL_PTR), hl
            ld a, stage02_spawn_x
            ld (RAM_STAGE_SPAWN_X), a
            ld a, stage02_spawn_y
            ld (RAM_STAGE_SPAWN_Y), a
            ret

stage_load_current:
            ld a, (RAM_STAGE_ID)
            or a
            jr z, stage_load_01
            jp stage_load_02

stage_enter_current:
            call stage_flash_transition
            call stage_load_current
            call player_respawn
            call reset_stage_entities
            call vdp_fill_background
            call stage_restore_palette
            ret

stage_enter_from_left:
            call stage_enter_current
            ld a, 8
            ld (RAM_PLAYER_X), a
            ret

stage_enter_from_right:
            call stage_enter_current
            ld a, SCREEN_PIXELS_X - 16
            ld (RAM_PLAYER_X), a
            ret

stage_try_advance:
            ld a, (RAM_STAGE_ID)
            cp 1
            ret z
            inc a
            ld (RAM_STAGE_ID), a
            call stage_enter_from_left
            scf
            ret

stage_try_retreat:
            ld a, (RAM_STAGE_ID)
            or a
            ret z
            dec a
            ld (RAM_STAGE_ID), a
            call stage_enter_from_right
            scf
            ret

stage_flash_transition:
            ld a, $0F
            ld (FORCLR), a
            xor a
            ld (BAKCLR), a
            ld (BDRCLR), a
            call CHGCLR
            halt
            halt
            ret

stage_restore_palette:
            ld a, $0F
            ld (FORCLR), a
            ld a, $01
            ld (BAKCLR), a
            ld (BDRCLR), a
            call CHGCLR
            ret

reset_stage_entities:
            ld a, 2
            ld (RAM_STAGE_RESET_TIMER), a
            call spawn_enemy_1
            call spawn_enemy_2
            ret

spawn_enemy_1:
            ld a, 1
            ld (RAM_ENEMY_ACTIVE), a
            ld a, (RAM_STAGE_ID)
            or a
            ld a, stage01_enemy_x
            jr z, spawn_enemy_1_store_x
            ld a, stage02_enemy_x
spawn_enemy_1_store_x:
            ld (RAM_ENEMY_X), a
            ld a, (RAM_STAGE_ID)
            or a
            ld a, stage01_enemy_y
            jr z, spawn_enemy_1_store_y
            ld a, stage02_enemy_y
spawn_enemy_1_store_y:
            ld (RAM_ENEMY_Y), a
            xor a
            ld (RAM_ENEMY_DIR), a
            ld a, ENEMY_START_HP
            ld (RAM_ENEMY_HP), a
            xor a
            ld (RAM_ENEMY_RESPAWN_TIMER), a
            ld (RAM_ENEMY_HURT_TIMER), a
            ret

spawn_enemy_2:
            ld a, 1
            ld (RAM_ENEMY2_ACTIVE), a
            ld a, (RAM_STAGE_ID)
            or a
            ld a, stage01_enemy2_x
            jr z, spawn_enemy_2_store_x
            ld a, stage02_enemy2_x
spawn_enemy_2_store_x:
            ld (RAM_ENEMY2_X), a
            ld a, (RAM_STAGE_ID)
            or a
            ld a, stage01_enemy2_y
            jr z, spawn_enemy_2_store_y
            ld a, stage02_enemy2_y
spawn_enemy_2_store_y:
            ld (RAM_ENEMY2_Y), a
            xor a
            ld (RAM_ENEMY2_DIR), a
            ld a, ENEMY_START_HP
            ld (RAM_ENEMY2_HP), a
            xor a
            ld (RAM_ENEMY2_RESPAWN_TIMER), a
            ld (RAM_ENEMY2_HURT_TIMER), a
            ret
