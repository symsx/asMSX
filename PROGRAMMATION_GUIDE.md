# Guide de Programmation Assembleur pour asMSX

Ce guide présente les règles et bonnes pratiques pour écrire du code assembleur Z80 destiné à être compilé avec asMSX, un cross-assembleur pour MSX.

## Table des matières

- [Structure de base](#structure-de-base)
- [Directives essentielles](#directives-essentielles)
- [Labels et symboles](#labels-et-symboles)
- [Formats numériques](#formats-numériques)
- [Définition de données](#définition-de-données)
- [Commentaires](#commentaires)
- [Syntaxe Z80](#syntaxe-z80)
- [Exemples pratiques](#exemples-pratiques)
- [Messages d'erreur courants](#messages-derreur-courants)

---

## Structure de base

Un fichier source asMSX suit cette structure générale :

```assembly
; En-tête et directives de configuration
.filename "MonProgramme"
.bios                    ; Active les définitions BIOS MSX
.page 1                  ; Commence à 4000h
.rom                     ; Génère une ROM

; Point d'entrée
.start INIT

; Code principal
INIT:
    ; Votre code ici
    ret

; Données
donnees:
    db 1,2,3,4,5

; Variables
variables:
    ds 10               ; Réserve 10 octets
```

### Format des lignes

Chaque ligne peut contenir :

```assembly
[label:]    [instruction/directive [paramètres]]    [; commentaire]
```

**Règles importantes :**
- Les espaces (tabs, espaces) sont ignorés
- Les lignes vides sont ignorées
- Pas de limite de longueur de ligne
- Sensible à la casse pour les labels

---

## Directives essentielles

### Configuration du type de sortie

#### ROM standard
```assembly
.page 1                 ; Commence en page 1 (4000h)
.start INIT            ; Point d'entrée du programme
.rom                    ; Génère un fichier ROM
```

#### MegaROM
```assembly
.megarom Konami        ; Types : Konami, KonamiSCC, ASCII8, ASCII16
.subpage 0 at 4000h    ; Définit une sous-page
.subpage 1 at 6000h    ; Autre sous-page
```

Tailles de sous-pages selon le mapper :
- **Konami** : 8 KB, jusqu'à 32 sous-pages (max 256 KB)
- **KonamiSCC** : 8 KB, jusqu'à 64 sous-pages (max 512 KB)
- **ASCII8** : 8 KB, jusqu'à 256 sous-pages (max 2 MB)
- **ASCII16** : 16 KB, jusqu'à 256 sous-pages (max 4 MB)

#### Programme BASIC chargeable
```assembly
.org 0C000h            ; Adresse de départ typique
.start INIT            ; Point d'entrée
.basic
```

Charger avec : `BLOAD"FICHIER.BIN",R`

#### Programme MSX-DOS
```assembly
.msxdos                ; Génère un fichier COM
                       ; Pas besoin de .org (toujours à 0100h)
```

### Positionnement en mémoire

```assembly
.org 8000h             ; Positionne à une adresse spécifique
; est équivalent à
.page 2                ; Page 2 = 8000h, Page 1 = 4000h, etc.
```

### Inclusion de fichiers

```assembly
.include "bibliotheque.asm"           ; Inclut du code source
.incbin "donnees.bin"                 ; Inclut un fichier binaire
.incbin "sprites.bin" skip 16         ; Saute les 16 premiers octets
.incbin "graphics.bin" size 256       ; N'inclut que 256 octets
.incbin "data.bin" skip 10 size 100   ; Combine skip et size
```

### Génération de fichiers cassette

```assembly
.cas "JEUABC"          ; Génère un fichier CAS
.wav "JEUABC"          ; Génère un fichier WAV (audio 44100Hz)
```

Nom limité à 6 caractères.

---

## Labels et symboles

### Labels globaux

```assembly
MAIN:                  ; Label global
    call FONCTION
    ret

FONCTION:
    nop
    ret
```

**Règles :**
- Commencent par une lettre ou underscore `_`
- Peuvent contenir lettres, chiffres et underscores
- Se terminent par deux-points `:`
- Sensibles à la casse : `Label:` ≠ `label:`

### Labels locaux

Les labels locaux permettent de réutiliser les mêmes noms dans différentes sections :

```assembly
FONCTION1:
@@boucle:              ; Label local avec @@
    djnz @@boucle
    ret

FONCTION2:
@@boucle:              ; Même nom, pas de conflit
    djnz @@boucle
    ret

; Alternative avec point
FONCTION3:
.loop:                 ; Label local avec .
    djnz .loop
    ret
```

**Important :** Les labels locaux ne sont valides que jusqu'au prochain label global.

### Constantes

```assembly
; Avec .equ
COULEUR_ROUGE  .equ  8
LARGEUR_ECRAN  .equ  32

; Utilisation
    ld a,COULEUR_ROUGE
    ld b,LARGEUR_ECRAN
```

### Variables assembleur

```assembly
compteur = 0           ; Initialisation
compteur = compteur + 1; Incrémentation
    ld a,compteur      ; Utilisation
compteur = compteur * 2; Opérations
```

### Adresse courante

```assembly
debut:
    db $ - debut       ; Calcule la taille depuis 'debut'
    
table:
    dw table           ; Stocke l'adresse de 'table'
```

---

## Formats numériques

### Décimal
```assembly
    ld a,255           ; Décimal standard
    ld bc,1000
```

### Hexadécimal (3 syntaxes)
```assembly
    ld hl,0x8000       ; Style C/C++
    ld de,$4000        ; Style Pascal
    ld a,0FFh          ; Style assembleur (attention au 0 initial!)
    ld b,0Ah           ; CORRECT : commence par 0
    ld b,Ah            ; ERREUR : doit commencer par un chiffre
```

### Octal (2 syntaxes)
```assembly
    ld a,077           ; Style C (commence par 0)
    ld b,77o           ; Style assembleur
```

### Binaire
```assembly
    ld a,11110000b     ; Suffixe 'b' ou 'B'
    ld b,10101010B
```

### Décimal flottant
```assembly
PI      equ 3.14159
DEMI    equ 0.5
RATIO   equ 16.9
```

---

## Définition de données

### Octets (8 bits)
```assembly
    db 10,20,30,40             ; Octets individuels
    db "Hello",0               ; Chaîne terminée par 0
    db "MSX",13,10,0           ; Avec codes de contrôle
    
    defb 100                   ; Synonyme de db
    dt "Texte"                 ; Synonyme de db pour texte
```

### Mots (16 bits)
```assembly
    dw 1000,2000,3000          ; Mots 16 bits (little-endian)
    dw ADRESSE_FONCTION        ; Pointeur de fonction
    
    defw 0x8000                ; Synonyme de dw
```

### Réservation d'espace
```assembly
    ds 100                     ; Réserve 100 octets
    defs 50                    ; Synonyme de ds
    
buffer:
    .byte                      ; Réserve 1 octet
position:
    .word                      ; Réserve 2 octets (1 mot)
```

### Expressions mathématiques
```assembly
tableau:
    db sin(pi*0.25)*127        ; Fonctions mathématiques
    dw 320*200                 ; Opérations arithmétiques
    db (128+64) >> 2           ; Avec parenthèses
    dw $ - tableau             ; Calcul de taille
```

---

## Commentaires

### Une ligne
```assembly
    ld a,10        ; Commentaire standard assembleur
    ld b,20        // Commentaire style C++
    inc a          -- Commentaire style Ada
```

### Plusieurs lignes
```assembly
/* Commentaire sur
   plusieurs lignes
   style C */

{ Commentaire sur
  plusieurs lignes
  style Pascal }
```

---

## Syntaxe Z80

### Syntaxe asMSX (par défaut)

asMSX utilise les **crochets** `[]` pour l'indirection mémoire :

```assembly
    ld a,[HL]          ; Charge depuis l'adresse pointée par HL
    ld [0C000h],a      ; Stocke à l'adresse 0C000h
    ld a,[IX+5]        ; Accès indexé
    ld [IY-3],b
```

Les **parenthèses** `()` sont réservées aux expressions arithmétiques :

```assembly
    ld a,(10+5)*2      ; Expression = 30
    ld bc,(256*3)+100  ; Expression = 868
```

### Syntaxe Zilog standard

Activer avec la directive `.zilog` :

```assembly
.zilog                 ; Active la syntaxe Zilog

    ld a,(HL)          ; Indirection avec parenthèses
    ld (0C000h),a
    ld a,[10+5]*2      ; Expressions avec crochets
```

### Instructions principales

```assembly
; Transfert de données
    ld a,10            ; Chargement immédiat
    ld b,c             ; Copie entre registres
    ld hl,8000h        ; Chargement 16 bits
    
; Arithmétique
    add a,5            ; Addition
    sub 10             ; Soustraction
    inc b              ; Incrémentation
    dec c              ; Décrémentation
    
; Logique
    and 0Fh            ; ET logique
    or 80h             ; OU logique
    xor a              ; XOR (efface A)
    
; Branchements
    jp 8000h           ; Saut inconditionnel
    jr LABEL           ; Saut relatif
    call FONCTION      ; Appel de fonction
    ret                ; Retour
    
; Conditions
    jp z,LABEL         ; Saute si zéro
    jp nz,LABEL        ; Saute si non-zéro
    call c,FONCTION    ; Appelle si carry
    ret nc             ; Retourne si pas de carry
```

---

## Exemples pratiques

### 1. Programme ROM simple

```assembly
; pong_simple.asm - Exemple de ROM basique
.filename "Pong"
.bios                  ; Active les routines BIOS MSX
.page 2                ; Commence à 8000h
.rom
.start INIT

; Constantes BIOS
CHGMOD  equ 005Fh      ; Change le mode d'écran
CHPUT   equ 00A2h      ; Affiche un caractère

INIT:
    ; Initialise l'écran en mode texte
    ld a,0
    call CHGMOD
    
    ; Affiche un message
    ld hl,MESSAGE
LOOP:
    ld a,[hl]
    or a               ; Teste si 0
    ret z              ; Retourne si fin de chaîne
    call CHPUT         ; Affiche le caractère
    inc hl
    jr LOOP

MESSAGE:
    db "Bonjour MSX!",13,10,0
```

### 2. Programme avec données graphiques

```assembly
.filename "Graphics"
.bios
.page 2
.rom
.start MAIN

; Adresses VRAM
CHRTBL  equ 0000h      ; Table de patterns
NAMTBL  equ 1800h      ; Table de noms
CLRTBL  equ 2000h      ; Table de couleurs

MAIN:
    ; Initialise le mode graphique 2
    ld a,2
    call 005Fh         ; CHGMOD
    
    ; Charge les patterns
    ld hl,SPRITES
    ld de,CHRTBL
    ld bc,256*8        ; 256 patterns de 8 octets
    call COPIER_VRAM
    
    ret

COPIER_VRAM:
    ; Copie de HL vers DE, BC octets
    ; (Code de copie ici)
    ret

SPRITES:
    .incbin "sprites.bin"
```

### 3. MegaROM avec plusieurs pages

```assembly
.filename "MegaGame"
.megarom Konami
.bios

; Sous-page 0 (toujours mappée en 4000h)
.subpage 0 at 4000h
INIT:
    call MENU
    ; Sélectionne la sous-page 1
    .select 1 at 6000h
    call NIVEAU1
    ret

MENU:
    ; Code du menu
    ret

; Sous-page 1
.subpage 1 at 6000h
NIVEAU1:
    ; Code du niveau 1
    ret

; Sous-page 2
.subpage 2 at 6000h
NIVEAU2:
    ; Code du niveau 2
    ret
```

### 4. Programme MSX-DOS

```assembly
.msxdos

; Point d'entrée MSX-DOS (toujours à 0100h)
START:
    ; Affiche un message
    ld de,MESSAGE
    ld c,9             ; Fonction 09h : afficher chaîne
    call 5             ; BDOS
    
    ; Termine le programme
    ld c,0             ; Fonction 00h : terminer
    jp 5               ; BDOS

MESSAGE:
    db "Programme MSX-DOS!$"
```

### 5. Utilisation de macros

```assembly
; Définition d'une macro
PUSH_ALL: MACRO
    push af
    push bc
    push de
    push hl
ENDM

POP_ALL: MACRO
    pop hl
    pop de
    pop bc
    pop af
ENDM

; Macro avec paramètres
COPY_BYTE: MACRO #SOURCE,#DEST
    ld a,[#SOURCE]
    ld [#DEST],a
ENDM

; Utilisation
FONCTION:
    PUSH_ALL           ; Sauvegarde tous les registres
    
    COPY_BYTE SOURCE_ADDR,DEST_ADDR
    
    POP_ALL            ; Restaure tous les registres
    ret
```

### 6. Assemblage conditionnel

```assembly
DEBUG = 1              ; Active le mode debug

.basic
.org 0C000h

START:
    ; Code principal
    call INITIALISER
    
    IF DEBUG
        ; Code de débogage seulement si DEBUG = 1
        ld hl,DEBUG_MSG
        call AFFICHER
    ENDIF
    
    call BOUCLE_PRINCIPALE
    ret

INITIALISER:
    ret

BOUCLE_PRINCIPALE:
    ret

IF DEBUG
DEBUG_MSG:
    db "Mode debug actif",0
ENDIF
```

### 7. Utilisation de REPT

```assembly
; Génération de tables
SINUS_TABLE:
X = 0
REPT 256
    db sin(PI * 2.0 * X / 256.0) * 127 + 128
    X = X + 1
ENDR

; Déroulement de boucle
COPIE_RAPIDE:
    ; Copie 16 octets sans boucle
    REPT 16
        ld a,[hl]
        ld [de],a
        inc hl
        inc de
    ENDR
    ret
```

---

## Messages d'erreur courants

### Erreurs de syntaxe

**undefined identifier 'NOM'**
- Un label ou symbole n'est pas défini
- Vérifiez l'orthographe et que le label existe

**undefined local label 'NOM'**
- Un label local est utilisé hors de sa portée
- Les labels locaux ne sont valides qu'entre deux labels globaux

**symbol redefinition 'NOM'**
- Un label ou constante est défini plusieurs fois
- Chaque nom doit être unique

**reserved word used as identifier 'NOM'**
- Vous utilisez un mot-clé comme nom de label
- Exemples : `ORG:`, `DB:`, `IF:` sont invalides

### Erreurs de valeur

**page out of range (X), valid range is 0-3**
- La directive `.page X` utilise une valeur invalide
- Utilisez 0, 1, 2 ou 3 uniquement

**wrong number of bytes to skip/include (X), must be positive**
- Paramètre `skip` ou `size` de `.incbin` est invalide
- Doit être un nombre positif

**16-bit overflow**
- Une valeur dépasse 65535 (0xFFFF)
- Utilisez une valeur plus petite ou vérifiez vos calculs

**8-bit overflow**
- Une valeur dépasse 255 (0xFF)
- Pour `ld a,X`, X doit être entre 0 et 255

### Erreurs de fichier

**binary file not found: 'fichier.bin'**
- Le fichier `.incbin` n'existe pas
- Vérifiez le chemin et le nom du fichier

**included binary shorter than expected: 'fichier.bin'**
- Le fichier binaire est plus court que prévu
- Vérifiez les paramètres `skip` et `size`

### Erreurs de structure

**ROM directive should preceed any code**
- `.rom` doit être avant le code
- Placez les directives au début du fichier

**ELSE without IF**
- `ELSE` sans `IF` correspondant
- Vérifiez la structure de vos blocs conditionnels

**ENDIF without IF**
- `ENDIF` sans `IF` correspondant
- Chaque `IF` doit avoir son `ENDIF`

---

## Bonnes pratiques

### Organisation du code

```assembly
; 1. En-tête et configuration
.filename "MonJeu"
.bios
.page 2
.rom
.start INIT

; 2. Constantes
LARGEUR     equ 32
HAUTEUR     equ 24
COULEUR_BG  equ 1

; 3. Point d'entrée principal
INIT:
    call INITIALISATION
    call BOUCLE_PRINCIPALE
    ret

; 4. Fonctions
INITIALISATION:
    ; Code...
    ret

BOUCLE_PRINCIPALE:
    ; Code...
    ret

; 5. Données
SPRITES:
    .incbin "sprites.bin"

MESSAGES:
    db "Texte",0

; 6. Variables (fin de la ROM)
VARIABLES:
    .byte     ; compteur
    .word     ; position
```

### Conventions de nommage

```assembly
; Labels de fonction : PascalCase
InitialiserEcran:
CalculerPosition:

; Constantes : MAJUSCULES_AVEC_UNDERSCORE
VITESSE_MAX     equ 5
NOMBRE_SPRITES  equ 16

; Variables : minuscules_avec_underscore
compteur_fps:
    .byte
position_joueur:
    .word

; Labels locaux : descriptifs
FONCTION:
@@boucle_principale:
@@fin:
```

### Commentaires utiles

```assembly
; BON : Explique le pourquoi
    xor a              ; Met A à 0 pour réinitialiser le compteur

; MOINS BON : Répète le code
    xor a              ; XOR A avec lui-même

; BON : Blocs commentés
;---------------------------------------
; INITIALISATION DE L'ÉCRAN
; Configure le mode 2 et charge les patterns
;---------------------------------------
INIT_SCREEN:
    ; ...
```

### Gestion de la mémoire

```assembly
; Déclarez les variables à la fin
    .org 0C000h        ; Code
CODE_START:
    ; ... votre code ...
CODE_END:

; Variables après le code
VARIABLES_START:
buffer:     ds 256     ; 256 octets de buffer
compteur:   .byte      ; 1 octet
position:   .word      ; 2 octets
VARIABLES_END:

; Calcul de la taille
CODE_SIZE   equ CODE_END - CODE_START
VAR_SIZE    equ VARIABLES_END - VARIABLES_START
```

---

## Ressources

### Documentation
- [Manuel complet asMSX](doc/asmsx.md) - Documentation exhaustive
- [CHANGELOG](CHANGELOG.md) - Historique des versions
- [Guide de style](doc/coding-style.md) - Conventions du projet

### Exemples de code
- `code/pong.asm` - Jeu Pong complet
- `code/robots.asm` - Autre exemple de jeu
- `hello.asm` - Programme simple pour débuter

### Outils
- **asMSX** - L'assembleur lui-même
- **BlueMSX** - Émulateur MSX avec support du débogage
- **mdlz80optimizer** - Optimiseur de code Z80 compatible

### Compilation

```bash
# Compilation simple
asmsx monfichier.asm

# Mode silencieux
asmsx -s monfichier.asm

# Mode verbeux (debug)
asmsx -v monfichier.asm

# Avec syntaxe Zilog
asmsx -z monfichier.asm

# Spécifier le fichier de sortie
asmsx -o sortie monfichier.asm
```

---

## Conclusion

Ce guide couvre les aspects essentiels de la programmation assembleur pour asMSX. Pour plus de détails :

1. Consultez le [manuel complet](doc/asmsx.md)
2. Étudiez les exemples dans le dossier `code/`
3. Testez vos programmes dans un émulateur MSX
4. N'hésitez pas à expérimenter !

**Bon assemblage sur MSX ! 🎮**
