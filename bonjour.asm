; Example: Simple 32KB ROM for MSX
; Compile with assembler that supports ROM format

.org 4000h    ; ROM starts at 4000h

; ROM header
db "AB"      ; ROM identification
dw init      ; INIT routine
dw 0         ; STATEMENT routine
dw 0         ; DEVICE routine
dw 0         ; TEXT routine
dw 0,0,0     ; Reserved

init:
    ; Basic ROM initialization
    di
    im 1
    ld sp,0F380h

    ; Set screen mode 0
    ld a,0
    call 005Fh   ; CHGMOD

    ; Display startup message
    ld hl,startup_msg
    call print_string

    ; Install hook for extended BIOS
    ld hl,ext_bios
    ld (0FFFEh),hl

    ei
    ret

startup_msg:
    db "Bonjour!",0

ext_bios:
    ; Extended BIOS routines go here
