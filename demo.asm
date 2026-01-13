; ============================================
; demo.asm - MegaROM KONAMI + I/O clavier
; ============================================

        .BIOS               ; symboles des routines BIOS MSX
        .MEGAROM KONAMI     ; MegaROM type KONAMI (banques 8K)
        .START EntryPoint   ; point d'entrée

        db "DEMO MEGAROM",1Ah    ; petite signature

; --------------------------------------------
; Constantes
; --------------------------------------------

MAXLEN  equ 40              ; longueur max de la ligne tapée
BUFADDR equ $C000           ; tampon en RAM (page 3)

; --------------------------------------------
; Entrée principale
; --------------------------------------------

EntryPoint:
        call INITXT         ; écran texte 0, efface l'écran
        call PrintHello     ; "Bonjour mon ami !"
        call AskAndEcho     ; saisie clavier + écho

MainLoop:
        halt                ; attendre une interruption
        jr   MainLoop       ; boucle infinie

; --------------------------------------------
; Affiche "Bonjour mon ami !" + retour à la ligne
; --------------------------------------------

PrintHello:
        ld   hl,HelloMsg
        call AfficheTexte
        call PrintNewLine
        ret

; --------------------------------------------
; Demande un texte puis l'affiche
; --------------------------------------------

AskAndEcho:
        ; affiche le texte de demande
        ld   hl,PromptMsg
        call AfficheTexte
        call PrintNewLine

        ; prépare le tampon de saisie
        ld   hl,BUFADDR     ; HL = adresse de début du tampon
        ld   b,MAXLEN       ; B = nombre de caractères libres

InputLoop:
        call CHGET          ; attendre une touche, code ASCII dans A

        cp   13             ; ENTER ? (CR)
        jr   z,EndInput

        cp   8              ; BACKSPACE ?
        jr   z,DoBackspace

        ; caractère normal
        ld   c,a            ; sauver le caractère dans C
        ld   a,b
        or   a
        jr   z,InputIgnore  ; plus de place dans le buffer

        ; il reste de la place : enregistrer + écho
        ld   a,c
        call CHPUT          ; écho à l'écran
        ld   [hl],a         ; stocke dans le tampon
        inc  hl
        dec  b
        jr   InputLoop

InputIgnore:
        ; tampon plein : petit BEEP (ASCII 7) et on ignore
        ld   a,7
        call CHPUT
        jr   InputLoop

; --------------------------------------------
; Gestion BACKSPACE : efface un caractère tapé
; --------------------------------------------

DoBackspace:
        ld   a,b
        cp   MAXLEN
        jr   z,InputLoop    ; rien à effacer (ligne vide)

        ; au moins un caractère à effacer
        inc  b              ; on récupère une place dans le tampon
        dec  hl             ; revient sur le dernier caractère

        ; séquence pour effacer visuellement : BS, espace, BS
        ld   a,8
        call CHPUT          ; curseur recule
        ld   a,' '
        call CHPUT          ; efface le caractère à l'écran
        ld   a,8
        call CHPUT          ; recule à nouveau
        jr   InputLoop

; --------------------------------------------
; Fin de saisie : affiche la ligne tapée
; --------------------------------------------

EndInput:
        ld   [hl],0         ; termine la chaîne par 0

        call PrintNewLine

        ld   hl,YouTypedMsg
        call AfficheTexte
        call PrintNewLine

        ld   hl,BUFADDR
        call AfficheTexte   ; affiche le texte saisi
        call PrintNewLine

        ret

; --------------------------------------------
; Routines utilitaires
; --------------------------------------------

; Affiche une chaîne terminée par 0 à l'adresse HL
AfficheTexte:
        ld   a,[hl]
        or   a
        ret  z              ; fin de chaîne (byte = 0)
        call CHPUT
        inc  hl
        jr   AfficheTexte

; Affiche retour à la ligne (CR/LF)
PrintNewLine:
        ld   a,13
        call CHPUT
        ld   a,10
        call CHPUT
        ret

; --------------------------------------------
; Données (en ROM)
; --------------------------------------------

HelloMsg:
        db  "Bonjour mon ami !",0

PromptMsg:
        db  "Tape un texte et appuie sur ENTREE :",0

YouTypedMsg:
        db  "Tu as tape :",0

; (Tout tient dans la sous-banque 0 : pas de .SUBPAGE ici)

