; ======================================================
; pong_scr2.asm - Mini Pong graphique SCREEN 2 (MSX1)
; MegaROM KONAMI, asMSX
; ======================================================

        .BIOS
        .MEGAROM KONAMI
        .START GameStart

        db "PONG SCR2",1Ah

; ------------------------------------------------------
; Constantes générales
; ------------------------------------------------------

NAME_TABLE      equ 1800h      ; base name table SCREEN 2
PATTERN_TABLE   equ 0000h      ; base pattern generator
COLOR_TABLE     equ 2000h      ; base color table

SCN_W_TILES     equ 32
SCN_H_TILES     equ 24

; Aire de jeu (en tuiles)
PLAY_TOP        equ 2
PLAY_BOTTOM     equ 21

PADDLE_X        equ 1          ; colonne de la raquette
PADDLE_SIZE     equ 4          ; hauteur en tuiles

PADDLE_MIN_Y    equ PLAY_TOP
PADDLE_MAX_Y    equ (PLAY_BOTTOM - PADDLE_SIZE + 1)

BALL_START_X    equ 15
BALL_START_Y    equ 12

; GTSTCK codes
STICK_CENTER    equ 0
STICK_UP        equ 1
STICK_DOWN      equ 5

; Patterns utilisés
PAT_BLANK       equ 0
PAT_BLOCK       equ 1          ; bloc plein pour raquette + balle

; ------------------------------------------------------
; Variables RAM (page 3)
; ------------------------------------------------------

PaddleY         equ 0C000h     ; Y (tuile) haut de la raquette
OldPaddleY      equ 0C001h

BallX           equ 0C002h     ; position balle (tuile)
BallY           equ 0C003h
OldBallX        equ 0C004h
OldBallY        equ 0C005h

BallDX          equ 0C006h     ; -1 ou +1
BallDY          equ 0C007h

Score           equ 0C008h     ; 0..9

; ------------------------------------------------------
; Point d'entrée
; ------------------------------------------------------

GameStart:
        call INIGRP           ; SCREEN 2,2

        call InitVRAM
        call InitGameObjects

MainLoop:
        call LireClavier
        call MetAJourBalle
        call DessineScene
        call PetitePause
        jr   MainLoop

; ------------------------------------------------------
; Initialisation VRAM (patterns, couleurs, fond)
; ------------------------------------------------------

InitVRAM:
        ; Efface la name table (32*24 = 768 octets) avec pattern 0
        ld   hl,NAME_TABLE
        ld   bc,SCN_W_TILES * SCN_H_TILES
        ld   a,PAT_BLANK
        call FILVRM

        ; Définit PATTERN 1 = bloc plein (8 lignes de 0FFh)
        ld   hl,PATTERN_TABLE + (PAT_BLOCK * 8)
        ld   bc,8
        ld   a,0FFh
        call FILVRM

        ; Couleurs pour PATTERN 1 : blanc sur bleu (FG=15, BG=4 -> 0F4h)
        ld   hl,COLOR_TABLE + (PAT_BLOCK * 8)
        ld   bc,8
        ld   a,0F4h
        call FILVRM

        ; Affiche le titre et le libellé du score en haut (texte BIOS)
        ld   d,0                ; X=0
        ld   e,0                ; Y=0
        call POSIT
        ld   hl,TitreMsg
        call AfficheTexte

        ld   d,0
        ld   e,1
        call POSIT
        ld   hl,ScoreMsg
        call AfficheTexte

        ret

; ------------------------------------------------------
; Initialisation des objets du jeu
; ------------------------------------------------------

InitGameObjects:
        ; Raquette au milieu verticalement
        ld   a,(PLAY_TOP + PLAY_BOTTOM - PADDLE_SIZE) / 2
        ld   [PaddleY],a
        ld   [OldPaddleY],a

        ; Balle au centre
        ld   a,BALL_START_X
        ld   [BallX],a
        ld   [OldBallX],a

        ld   a,BALL_START_Y
        ld   [BallY],a
        ld   [OldBallY],a

        ; Direction de base : vers la droite, diagonale
        ld   a,1
        ld   [BallDX],a
        ld   [BallDY],a

        ; Score = 0
        ld   a,0
        ld   [Score],a

        ret

; ------------------------------------------------------
; Lecture clavier (flèches) via GTSTCK(0)
; ------------------------------------------------------

LireClavier:
        ; sauvegarde ancienne position raquette
        ld   a,[PaddleY]
        ld   [OldPaddleY],a

        ; lit le "stick" 0
        ld   a,0
        call GTSTCK           ; résultat dans A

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

; ------------------------------------------------------
; Mise à jour de la balle
; ------------------------------------------------------

MetAJourBalle:
        ; sauvegarde ancienne position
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

        ; rebond en haut / bas
        ld   a,[BallY]
        cp   PLAY_TOP
        jr   nc,CheckBottom

        ; trop haut
        ld   a,PLAY_TOP
        ld   [BallY],a
        call InverseDY
        jr   CheckLeftRight

CheckBottom:
        ld   a,[BallY]
        cp   PLAY_BOTTOM
        jr   c,CheckLeftRight

        ; trop bas
        ld   a,PLAY_BOTTOM
        ld   [BallY],a
        call InverseDY

; rebond horizontal / collision raquette
CheckLeftRight:
        ld   a,[BallX]
        cp   PADDLE_X
        jr   nz,CheckRight

        ; test collision avec la raquette
        ld   a,[BallY]
        ld   b,a                 ; b = Y balle

        ld   a,[PaddleY]
        ld   c,a                 ; c = haut raquette
        ld   d,a
        add  a,PADDLE_SIZE-1     ; a = bas raquette
        ld   e,a

        ; b entre c et e ?
        ld   a,b
        cp   c
        jr   c,MissPaddle
        ld   a,b
        cp   e
        jr   nc,MissPaddle

        ; touche la raquette : rebond vers la droite
        ld   a,1
        ld   [BallDX],a
        ld   a,PADDLE_X+1
        ld   [BallX],a

        ; incrémente le score (0..9)
        ld   a,[Score]
        cp   9
        jr   z,NoIncScore
        inc  a
        ld   [Score],a
NoIncScore:
        ret

MissPaddle:
        ; raté : reset balle et score
        call ResetBalle
        ret

CheckRight:
        ; limite droite (contre le bord droit logique)
        ld   a,[BallX]
        cp   SCN_W_TILES-2
        jr   c,FinMajBalle

        ld   a,SCN_W_TILES-2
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
        ld   a,0FFh            ; -1
        ld   [BallDX],a
        ld   a,1
        ld   [BallDY],a

        ; Score = 0
        ld   a,0
        ld   [Score],a
        ret

; ------------------------------------------------------
; Dessin scène (VRAM)
; ------------------------------------------------------

DessineScene:
        ; efface ancienne raquette
        ld   a,[OldPaddleY]
        ld   b,PADDLE_SIZE
EffPaddleLoop:
        ld   d,PADDLE_X
        ld   e,a
        ld   c,PAT_BLANK
        call SetTile
        inc  a
        dec  b
        jr   nz,EffPaddleLoop

        ; dessine nouvelle raquette
        ld   a,[PaddleY]
        ld   b,PADDLE_SIZE
DrawPaddleLoop:
        ld   d,PADDLE_X
        ld   e,a
        ld   c,PAT_BLOCK
        call SetTile
        inc  a
        dec  b
        jr   nz,DrawPaddleLoop

        ; efface ancienne balle
        ld   a,[OldBallX]
        ld   d,a
        ld   a,[OldBallY]
        ld   e,a
        ld   c,PAT_BLANK
        call SetTile

        ; dessine balle
        ld   a,[BallX]
        ld   d,a
        ld   a,[BallY]
        ld   e,a
        ld   c,PAT_BLOCK
        call SetTile

        ; affiche le score en texte en haut
        call AfficheScore

        ret

; ------------------------------------------------------
; SetTile : place un pattern C en (D=X, E=Y) dans la name table
; ------------------------------------------------------
; Entrée : D = X (0..31), E = Y (0..23), C = numéro de pattern
; Utilise : A, HL, DE
; ------------------------------------------------------

SetTile:
        ; HL = Y * 32
        ld   h,0
        ld   l,e
        add  hl,hl        ; *2
        add  hl,hl        ; *4
        add  hl,hl        ; *8
        add  hl,hl        ; *16
        add  hl,hl        ; *32

        ; HL = HL + X
        ld   a,d
        ld   e,a
        ld   d,0
        add  hl,de

        ; HL = HL + NAME_TABLE
        ld   de,NAME_TABLE
        add  hl,de

        ; écrire C à l'adresse HL en VRAM
        ld   a,c
        call WRTVRM
        ret

; ------------------------------------------------------
; Affichage du score en texte (CHPUT + POSIT)
; ------------------------------------------------------

AfficheScore:
        ld   d,7               ; position après "Score: "
        ld   e,1
        call POSIT

        ld   a,[Score]
        add  a,'0'
        call CHPUT
        ret

; ------------------------------------------------------
; Utilitaires généraux
; ------------------------------------------------------

AfficheTexte:
        ld   a,[hl]
        or   a
        ret  z
        call CHPUT
        inc  hl
        jr   AfficheTexte

PetitePause:
        ld   b,0
BoucleExt:
        ld   c,0
BoucleInt:
        dec  c
        jr   nz,BoucleInt
        dec  b
        jr   nz,BoucleExt
        ret

; ------------------------------------------------------
; Données (ROM)
; ------------------------------------------------------

TitreMsg:
        db "PONG SCREEN2 - FLECHES POUR JOUER",0

ScoreMsg:
        db "Score: ",0

