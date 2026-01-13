; Program name: COUCOU.BIN
; Assemble with asMSX

        .ORG 0C000h     ; The program starts at C000h
        .START DEBUT    ; Entry point of the program

DEBUT:   LD HL,MSG      ; Load the address of the message into HL
        CALL AFFICHE    ; Call the AFFICHE routine
        JP END           ; Jump to end

MSG:     DB "Coucou",0    ; The message to be displayed

AFFICHE: LD A,[HL]       ; Load byte from memory at address indicated by HL into A
        OR A             ; Check if A is zero (end of the message)
        RET Z            ; If A = 0, return (end of the print)
        CALL CHPUT        ; Call the routine to display a character
        INC HL           ; Increment the HL value
        JR AFFICHE       ; Relative jump to the address in the label AFFICHE

END:     RET             ; Return to MSX-BASIC environment
