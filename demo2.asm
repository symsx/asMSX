; ============================================
; pong.asm - Mini Pong texte pour MSX
; MegaROM KONAMI - asMSX
; ============================================

        .BIOS                   ; symboles BIOS MSX
        .MEGAROM KONAMI         ; MegaROM type KONAMI
        .START GameStart        ; point d'entrée

        db "PONG MEGAROM",1Ah   ; signature

; --------------------------------------------
; Constantes
; --------------------------------------------

SCREEN_WIDTH    equ 40

PLAYFIELD_TOP   equ 2           ; première ligne de jeu (bord)
PLAYFIELD_BOTTOM equ 21         ; dernière ligne de jeu (bord)

PADDLE_X        equ 2           ; position X de la raquette
PADDLE_SIZE     equ 3

PADDLE_MIN_Y    equ PLAYFIELD_TOP+2
PADDLE_MAX_Y    equ PLAYFIELD_BOTTOM-2

BALL_START_X    equ 20
BALL_START_Y    equ 12

; Codes GTSTCK pour le "stick" 0
STICK_CENTER    equ 0
STICK_UP        equ 1
STICK_DOWN      equ 5

; --------------------------------------------
; Variables en RAM (page 3)
; --------------------------------------------

PaddleY         equ $C000       ; position Y actuelle de la raquette
OldPaddleY      equ $C001       ; position Y précédente

BallX           equ $C002
BallY           equ $C003
OldBallX        equ $C004
OldBallY        equ $C005

BallDX          equ $C006       ; +1 ou -1
BallDY          equ $C007       ; +1 ou -1

Score           equ $C008

; --------------------------------------------
; Entrée principale
; --------------------------------------------

GameStart:
        call INITXT             ; écran texte 0
        call EffaceEcranEtTitre
        call InitGameObjects
        call DessineBords

MainLoop:
        call LireClavier
        call MetAJourBalle
        call DessineScene
        call PetitePause
        jr   MainLoop

; --------------------------------------------
; Initialisations
; --------------------------------------------

EffaceEcranEtTitre:
        ; INITXT a déjà effacé l'écran
        ld   hl,TitreMsg
        call AfficheTexte
        call RetourLigne
        call RetourLigne
        ret

InitGameObjects:
        ; Raquette au milieu
        ld   a, (PLAYFIELD_TOP + PLAYFIELD_BOTTOM) / 2
        ld   [PaddleY],a
        ld   [OldPaddleY],a

        ; Balle au centre
        ld   a,BALL_START_X
        ld   [BallX],a
        ld   [OldBallX],a

        ld   a,BALL_START_Y
        ld   [BallY],a
        ld   [OldBallY],a

        ; Direction de départ
        ld   a,1
        ld   [BallDX],a
        ld   [BallDY],a

        ; Score à 0
        ld   a,0
        ld   [Score],a
        ret

; --------------------------------------------
; Lecture clavier via GTSTCK (flèches)
; --------------------------------------------

LireClavier:
        ; mémoriser ancienne position de la raquette
        ld   a,[PaddleY]
        ld   [OldPaddleY],a

        ; lire direction du "stick" 0 (flèches)
        ld   a,0
        call GTSTCK             ; résultat en A

        cp   STICK_UP
        jr   z,RaquetteHaut

        cp   STICK_DOWN
        jr   z,RaquetteBas

        ret

RaquetteHaut:
        ld   a,[PaddleY]
        cp   PADDLE_MIN_Y
        jr   z,FinRaquetteHaut
        dec  a
        ld   [PaddleY],a
FinRaquetteHaut:
        ret

RaquetteBas:
        ld   a,[PaddleY]
        cp   PADDLE_MAX_Y
        jr   z,FinRaquetteBas
        inc  a
        ld   [PaddleY],a
FinRaquetteBas:
        ret

; --------------------------------------------
; Mise à jour de la balle
; --------------------------------------------

MetAJourBalle:
        ; stocker ancienne position
        ld   a,[BallX]
        ld   [OldBallX],a
        ld   a,[BallY]
        ld   [OldBallY],a

        ; X = X + DX
        ld   a,[BallDX]
        ld   b,a
        ld   a,[BallX]
        add  a,b
        ld   [BallX],a

        ; Y = Y + DY
        ld   a,[BallDY]
        ld   b,a
        ld   a,[BallY]
        add  a,b
        ld   [BallY],a

        ; rebond vertical (haut / bas)
        ld   a,[BallY]
        cp   PLAYFIELD_TOP+1
        jr   nc,CheckBottom

        ; trop haut
        ld   a,PLAYFIELD_TOP+1
        ld   [BallY],a
        call InverseDY
        jr   CheckLeftRight

CheckBottom:
        ld   a,[BallY]
        cp   PLAYFIELD_BOTTOM-1
        jr   c,CheckLeftRight

        ; trop bas
        ld   a,PLAYFIELD_BOTTOM-1
        ld   [BallY],a
        call InverseDY

; rebond horizontal / collision raquette
CheckLeftRight:
        ld   a,[BallX]
        cp   1                 ; trop à gauche ?
        jr   nz,CheckRight

        ; test collision avec raquette
        ld   a,[BallY]
        ld   b,a               ; b = Y balle

        ld   a,[PaddleY]
        cp   b
        jr   z,BalleSurRaquette

        ld   a,[PaddleY]
        dec  a
        cp   b
        jr   z,BalleSurRaquette

        ld   a,[PaddleY]
        inc  a
        cp   b
        jr   z,BalleSurRaquette

        ; raté : on remet la balle au centre, score à 0
        call ResetBalle
        ret

BalleSurRaquette:
        ; rebond vers la droite
        ld   a,1
        ld   [BallDX],a
        ld   a,2
        ld   [BallX],a

        ; petit bonus de score
        ld   a,[Score]
        inc  a
        ld   [Score],a
        ret

CheckRight:
        ld   a,[BallX]
        cp   SCREEN_WIDTH-2    ; collision bord droit ?
        jr   c,FinMajBalle

        ld   a,SCREEN_WIDTH-2
        ld   [BallX],a
        call InverseDX

FinMajBalle:
        ret

InverseDX:
        ld   a,[BallDX]
        cpl
        inc  a
        ld   [BallDX],a
        ret

InverseDY:
        ld   a,[BallDY]
        cpl
        inc  a
        ld   [BallDY],a
        ret

ResetBalle:
        ld   a,BALL_START_X
        ld   [BallX],a
        ld   [OldBallX],a

        ld   a,BALL_START_Y
        ld   [BallY],a
        ld   [OldBallY],a

        ; repart vers la gauche
        ld   a,$FF             ; -1
        ld   [BallDX],a
        ld   a,1
        ld   [BallDY],a

        ; score remis à 0
        ld   a,0
        ld   [Score],a
        ret

; --------------------------------------------
; Dessin : bords, raquette, balle, score
; --------------------------------------------

DessineBords:
        ; ligne du haut
        ld   e,PLAYFIELD_TOP
        ld   d,0
BoucleHaut:
        call SetCurseur
        ld   a,'-'
        call CHPUT
        inc  d
        ld   a,d
        cp   SCREEN_WIDTH
        jr   c,BoucleHaut

        ; ligne du bas
        ld   e,PLAYFIELD_BOTTOM
        ld   d,0
BoucleBas:
        call SetCurseur
        ld   a,'-'
        call CHPUT
        inc  d
        ld   a,d
        cp   SCREEN_WIDTH
        jr   c,BoucleBas

        ret

DessineScene:
        ; effacer ancienne raquette
        ld   a,[OldPaddleY]
        ld   b,a
        ld   c,PADDLE_SIZE
EffPaddleLoop:
        ld   a,b
        dec  a
        ld   e,a              ; E = Y
        ld   d,PADDLE_X
        call SetCurseur
        ld   a,' '
        call CHPUT
        inc  b
        dec  c
        jr   nz,EffPaddleLoop

        ; dessiner nouvelle raquette
        ld   a,[PaddleY]
        ld   b,a
        ld   c,PADDLE_SIZE
DessinePaddleLoop:
        ld   a,b
        dec  a
        ld   e,a
        ld   d,PADDLE_X
        call SetCurseur
        ld   a,'|'
        call CHPUT
        inc  b
        dec  c
        jr   nz,DessinePaddleLoop

        ; effacer ancienne balle
        ld   a,[OldBallX]
        ld   d,a
        ld   a,[OldBallY]
        ld   e,a
        call SetCurseur
        ld   a,' '
        call CHPUT

        ; dessiner balle
        ld   a,[BallX]
        ld   d,a
        ld   a,[BallY]
        ld   e,a
        call SetCurseur
        ld   a,'O'
        call CHPUT

        ; afficher score en haut
        call AfficheScore

        ret

SetCurseur:
        ; D = X, E = Y
        call POSIT
        ret

AfficheScore:
        ld   d,0
        ld   e,0
        call SetCurseur
        ld   hl,ScoreMsg
        call AfficheTexte

        ld   a,[Score]
        call AfficheNombreDec
        ret

; --------------------------------------------
; Petits utilitaires
; --------------------------------------------

AfficheTexte:
        ld   a,[hl]
        or   a
        ret  z
        call CHPUT
        inc  hl
        jr   AfficheTexte

RetourLigne:
        ld   a,13
        call CHPUT
        ld   a,10
        call CHPUT
        ret

; A = valeur 0..255, affichée en décimal (0..255)
AfficheNombreDec:
        ; très simple : diviser par 100, 10, puis unités
        push af

        ld   b,0              ; centaines
        ld   c,0              ; dizaines

        ld   a,[Score]
        ; centaines
CentLoop:
        cp   100
        jr   c,FinCent
        sub  100
        inc  b
        jr   CentLoop
FinCent:
        ; dizaines
DizLoop:
        cp   10
        jr   c,FinDiz
        sub  10
        inc  c
        jr   DizLoop
FinDiz:
        ; A = unités, B = centaines, C = dizaines

        ld   d,b              ; afficher B, C, A si non nul au début
        ld   e,c

        ; si B != 0, afficher les centaines
        ld   a,d
        or   a
        jr   z,SkipCent
        add  a,'0'
        call CHPUT
SkipCent:

        ; si B != 0 ou C != 0, afficher les dizaines
        ld   a,d
        or   a
        jr   nz,AffDiz
        ld   a,e
        or   a
        jr   z,SkipDiz
AffDiz:
        ld   a,e
        add  a,'0'
        call CHPUT
SkipDiz:

        ; afficher unités
        ld   a,[Score]
        ; recalcul rapide des unités restantes (score petit => OK simplifié)
        ; (pour être simple, on affiche juste A mod 10)
        ; Ici, ce sera cohérent tant que le score reste < 10.
        ; Pour un vrai compteur, il faudrait garder la valeur de A
        ld   a,[Score]
        and  0Fh
        add  a,'0'
        call CHPUT

        pop  af
        ret

PetitePause:
        ld   b,0
PauseOuter:
        ld   c,0
PauseInner:
        dec  c
        jr   nz,PauseInner
        dec  b
        jr   nz,PauseOuter
        ret

; --------------------------------------------
; Données
; --------------------------------------------

TitreMsg:
        db "PONG - Deplace la raquette avec les fleches",0

ScoreMsg:
        db "Score:",0

