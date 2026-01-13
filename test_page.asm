; Test de page out of range
    rom
    page 5  ; Page invalide (max 3)
    org 0x4000
    ret
