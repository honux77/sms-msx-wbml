poll_input:
            ld a, 1
            call GTSTCK
            ld (RAM_STICK), a
            or a
            jr nz, poll_trigger_buttons

            ld a, 8
            call SNSMAT
            ld b, a
            ld a, 0
            bit 4, b
            jr z, stick_left
            bit 7, b
            jr z, stick_right
            bit 5, b
            jr z, stick_up
            bit 6, b
            jr z, stick_down
            jr poll_trigger_buttons

stick_left:
            ld a, 7
            bit 5, b
            jr z, stick_up_left
            bit 6, b
            jr z, stick_down_left
            jr store_stick

stick_right:
            ld a, 3
            bit 5, b
            jr z, stick_up_right
            bit 6, b
            jr z, stick_down_right
            jr store_stick

stick_up:
            ld a, 1
            jr store_stick

stick_down:
            ld a, 5
            jr store_stick

stick_up_left:
            ld a, 8
            jr store_stick

stick_down_left:
            ld a, 6
            jr store_stick

stick_up_right:
            ld a, 2
            jr store_stick

stick_down_right:
            ld a, 4

store_stick:
            ld (RAM_STICK), a

poll_trigger_buttons:
            ld a, (RAM_TRIGGER)
            ld (RAM_PREV_TRIGGER), a

            ld a, 1
            call GTTRIG
            ld (RAM_TRIGGER), a
            ld b, a
            ld a, (RAM_PREV_TRIGGER)
            cpl
            and b
            ld (RAM_TRIGGER_EDGE), a

            ld a, (RAM_JUMP_BUTTON)
            ld (RAM_PREV_JUMP), a

            ld a, 3
            call GTTRIG
            ld (RAM_JUMP_BUTTON), a
            ld b, a
            ld a, (RAM_PREV_JUMP)
            cpl
            and b
            ld (RAM_JUMP_EDGE), a
            ret
