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

            ld a, 96
            ld (RAM_PLAYER_X), a
            ld a, 96
            ld (RAM_PLAYER_Y), a
            xor a
            ld (RAM_PLAYER_FACING), a
            ld (RAM_PLAYER_ACTION), a
            ld (RAM_PLAYER_TIMER), a

            ld hl, NAME_TABLE
            ld (RAM_PREV_VRAM_ADDR), hl

            ld hl, RAM_SAT_SHADOW
            ld (hl), 96
            inc hl
            ld (hl), 96
            inc hl
            ld (hl), SPRITE_PATTERN
            inc hl
            ld (hl), SPRITE_COLOR
            inc hl
            ld (hl), 208
            ret
