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

            call stage_load_01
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

reset_stage_entities:
            ld a, 1
            ld (RAM_ENEMY_ACTIVE), a
            ld a, stage01_enemy_x
            ld (RAM_ENEMY_X), a
            ld a, stage01_enemy_y
            ld (RAM_ENEMY_Y), a
            xor a
            ld (RAM_ENEMY_DIR), a
            ld a, 2
            ld (RAM_STAGE_RESET_TIMER), a
            xor a
            ld (RAM_ENEMY_RESPAWN_TIMER), a
            ret
