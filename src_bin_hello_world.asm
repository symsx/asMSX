; Example: Simple BIN program for MSX-BASIC
; Save as HELLO.BIN and load with BLOAD"HELLO.BIN",R
.basic
.org 0C000h   ; Typical start address for BIN files

start:
    ; Set screen to text mode
    ld a,0
    call 005Fh   ; CHGMOD (change screen mode)
    
    ; Print message
    ld hl,message
print_loop:
    ld a,[hl]
    or a
    jr z,done
    call 00A2h   ; CHPUT (display character)
    inc hl
    jr print_loop

done:
    ret

message:
    db "Hello MSX from BIN!",0

end:
