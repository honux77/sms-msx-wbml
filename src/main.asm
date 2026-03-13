; Wonder Boy in Monster Land MSX2+ port skeleton
;
; This is an MSX2+ bring-up ROM with a minimal VDP-oriented runtime:
; - cartridge boot
; - screen mode setup
; - controller polling
; - state update
; - sprite-based marker rendering

ROM_START EQU $4000
ROM_SIZE  EQU $4000

CHGMOD   EQU $005F
CHGCLR   EQU $0062
CLRSPR   EQU $0069
FILVRM   EQU $0056
LDIRVM   EQU $005C
WRTVRM   EQU $004D
GTSTCK   EQU $00D5
GTTRIG   EQU $00D8

CLIKSW   EQU $F3DB
FORCLR   EQU $F3E9
BAKCLR   EQU $F3EA
BDRCLR   EQU $F3EB

SCREEN1_MODE       EQU $01
PATTERN_TABLE      EQU $0000
NAME_TABLE         EQU $1800
COLOR_TABLE        EQU $2000
SPRITE_ATTR_TABLE  EQU $1B00
SPRITE_PTN_TABLE   EQU $3800

BG_TILE_A          EQU $00
BG_TILE_B          EQU $01
MARKER_TILE        EQU $02
MARKER_COLOR       EQU $F1
SPRITE_PATTERN     EQU $00
SPRITE_PATTERN_TRIGGER EQU $01
SPRITE_COLOR       EQU $0F
SCREEN_COLUMNS     EQU 32
SCREEN_ROWS        EQU 24
SCREEN_PIXELS_X    EQU 256
SCREEN_PIXELS_Y    EQU 192

RAM_STICK          EQU $C000
RAM_TRIGGER        EQU $C001
RAM_PREV_TRIGGER   EQU $C005
RAM_TRIGGER_EDGE   EQU $C006
RAM_FRAME_COUNTER  EQU $C007
RAM_PLAYER_OBJ     EQU $C020
RAM_PLAYER_FACING  EQU RAM_PLAYER_OBJ + 0
RAM_PLAYER_ACTION  EQU RAM_PLAYER_OBJ + 1
RAM_PLAYER_TIMER   EQU RAM_PLAYER_OBJ + 2
RAM_PLAYER_X       EQU RAM_PLAYER_OBJ + 7
RAM_PLAYER_Y       EQU RAM_PLAYER_OBJ + 10
RAM_PREV_VRAM_ADDR EQU $C004
RAM_SAT_SHADOW     EQU $C010

PLAYER_FACING_LEFT   EQU $00
PLAYER_FACING_RIGHT  EQU $01

PLAYER_ACTION_IDLE    EQU $00
PLAYER_ACTION_MOVE    EQU $01
PLAYER_ACTION_UP      EQU $02
PLAYER_ACTION_DOWN    EQU $03
PLAYER_ACTION_TRIGGER EQU $04

ACTION_TICKS_TRIGGER  EQU $10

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

            ld a, $0F
            ld (FORCLR), a
            ld a, $01
            ld (BAKCLR), a
            ld (BDRCLR), a
            call CHGCLR

            ld a, SCREEN1_MODE
            call CHGMOD
            call CLRSPR
            call init_state
            call vdp_init

            call render_frame

main_loop:
            halt
            call poll_input
            call player_update
            call render_frame
            jr main_loop

            INCLUDE "state.asm"
            INCLUDE "input.asm"
            INCLUDE "player.asm"
            INCLUDE "vdp.asm"

            DS ROM_START + ROM_SIZE - $, $FF
