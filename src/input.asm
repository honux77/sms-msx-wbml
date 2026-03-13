poll_input:
            ld a, 0
            call GTSTCK
            ld (RAM_STICK), a

            ld a, (RAM_TRIGGER)
            ld (RAM_PREV_TRIGGER), a

            ld a, 0
            call GTTRIG
            ld (RAM_TRIGGER), a
            ld b, a
            ld a, (RAM_PREV_TRIGGER)
            cpl
            and b
            ld (RAM_TRIGGER_EDGE), a
            ret
