; Test des différents messages d'erreur améliorés
    org 0x4000

; Test d'identifiant non défini
test_label:
    ld a, UNDEFINED_SYMBOL
    
; Test de redéfinition de symbole
MY_CONST equ 10
MY_CONST equ 20  ; Devrait générer une erreur

    ret
