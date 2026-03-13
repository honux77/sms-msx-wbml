player_update:
            ld a, (RAM_FRAME_COUNTER)
            inc a
            ld (RAM_FRAME_COUNTER), a

            ld a, (RAM_PLAYER_ACTION)
            cp PLAYER_ACTION_TRIGGER
            jr z, player_update_trigger

            ld a, (RAM_TRIGGER_EDGE)
            or a
            jr z, player_check_left
            ld a, PLAYER_ACTION_TRIGGER
            ld (RAM_PLAYER_ACTION), a
            ld a, ACTION_TICKS_TRIGGER
            ld (RAM_PLAYER_TIMER), a
            ret

player_check_left:
            ld a, (RAM_STICK)
            cp 7
            jr z, player_move_left
            cp 6
            jr z, player_move_left
            cp 8
            jr z, player_move_left
            cp 3
            jr z, player_check_right
            cp 2
            jr z, player_check_right
            cp 4
            jr z, player_check_right
            cp 1
            jr z, player_check_up
            cp 5
            jr z, player_check_down
            jp player_set_idle

player_move_left:
            call player_set_left_move
            ld a, (RAM_PLAYER_X)
            or a
            jr z, player_check_right
            dec a
            ld (RAM_PLAYER_X), a
            ret

player_check_right:
            call player_set_right_move
            ld a, (RAM_PLAYER_X)
            cp SCREEN_PIXELS_X - 8
            jr z, player_check_up
            inc a
            ld (RAM_PLAYER_X), a
            ret

player_check_up:
            ld a, PLAYER_ACTION_UP
            ld (RAM_PLAYER_ACTION), a
            xor a
            ld (RAM_PLAYER_TIMER), a
            ld a, (RAM_PLAYER_Y)
            or a
            jr z, player_check_down
            dec a
            ld (RAM_PLAYER_Y), a
            ret

player_check_down:
            ld a, PLAYER_ACTION_DOWN
            ld (RAM_PLAYER_ACTION), a
            xor a
            ld (RAM_PLAYER_TIMER), a
            ld a, (RAM_PLAYER_Y)
            cp SCREEN_PIXELS_Y - 1
            ret z
            inc a
            ld (RAM_PLAYER_Y), a
            ret

player_update_trigger:
            ld a, (RAM_PLAYER_TIMER)
            or a
            jr z, player_finish_trigger
            dec a
            ld (RAM_PLAYER_TIMER), a
            ret

player_finish_trigger:
            ld a, (RAM_STICK)
            cp 7
            jr z, player_finish_left
            cp 3
            jr z, player_finish_right
            jp player_set_idle

player_finish_left:
            jp player_set_left_move

player_finish_right:
            jp player_set_right_move

player_set_idle:
            ld a, PLAYER_ACTION_IDLE
            ld (RAM_PLAYER_ACTION), a
            xor a
            ld (RAM_PLAYER_TIMER), a
            ret

player_set_left_move:
            xor a
            ld (RAM_PLAYER_FACING), a
            ld a, PLAYER_ACTION_MOVE
            ld (RAM_PLAYER_ACTION), a
            xor a
            ld (RAM_PLAYER_TIMER), a
            ret

player_set_right_move:
            ld a, PLAYER_FACING_RIGHT
            ld (RAM_PLAYER_FACING), a
            ld a, PLAYER_ACTION_MOVE
            ld (RAM_PLAYER_ACTION), a
            xor a
            ld (RAM_PLAYER_TIMER), a
            ret
