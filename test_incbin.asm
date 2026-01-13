; Test de fichier binaire introuvable
    org 0x4000
    incbin "fichier_inexistant.bin"
    ret
