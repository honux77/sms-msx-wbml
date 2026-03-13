; Wonder Boy in Monster Land MSX2+ port skeleton
;
; This is a minimal cartridge ROM for MSX2+ bring-up. It keeps BIOS usage
; simple so the build can verify cartridge startup, frame timing, and input.

ROM_START EQU $4000
ROM_SIZE  EQU $4000

CHGMOD   EQU $005F
CHGCLR   EQU $0062
CLS      EQU $00C3
CHPUT    EQU $00A2
GTSTCK   EQU $00D5
GTTRIG   EQU $00D8

CLIKSW   EQU $F3DB
FORCLR   EQU $F3E9
BAKCLR   EQU $F3EA
BDRCLR   EQU $F3EB

            ORG ROM_START

            DB "AB"
            DW init
            DW 0
            DW 0
            DW 0
            DS 6, 0

init:
            di
            ld sp, $F380

            xor a
            ld (CLIKSW), a

            ld a, 0x0F
            ld (FORCLR), a
            ld a, 0x01
            ld (BAKCLR), a
            ld (BDRCLR), a
            call CHGCLR

            xor a
            call CHGMOD
            call CLS

            ld hl, banner_text
            call print_string

main_loop:
            halt
            call update_status
            jr main_loop

update_status:
            ld a, 0
            call GTSTCK
            ld hl, stick_prefix
            call print_string
            call print_hex8

            ld a, 0
            call GTTRIG
            ld hl, trigger_prefix
            call print_string
            call print_hex8

            ld hl, footer_text
            jp print_string

print_string:
            ld a, (hl)
            or a
            ret z
            call CHPUT
            inc hl
            jr print_string

print_hex8:
            push af
            rrca
            rrca
            rrca
            rrca
            call print_nibble
            pop af
print_nibble:
            and $0F
            add a, "0"
            cp "9" + 1
            jr c, print_char
            add a, 7
print_char:
            jp CHPUT

banner_text:
            DB 12, "WBML MSX2+ SKELETON", 13, 10
            DB "ROM boot OK", 13, 10
            DB "Use this ROM to verify startup,", 13, 10
            DB "frame timing, and input polling.", 13, 10, 13, 10
            DB 0

stick_prefix:
            DB 13, "Stick: 0x", 0

trigger_prefix:
            DB "  Trigger: 0x", 0

footer_text:
            DB "  ", 0

            DS ROM_START + ROM_SIZE - $, $FF
