ORG 100h

;Veriler ve degiskenler
JMP BASLAT

; Engeller (Y, X, Uzunluk, YOn)
T1_UST    DB 4, 15, 7, 0
T1_SAP    DB 5, 18, 5, 1

L1_DIK    DB 12, 8, 5, 1
L1_YAT    DB 16, 9, 3, 0 

RT_TABAN  DB 14, 24, 9, 0
RT_SAP    DB 9, 28, 6, 1 

T2_UST    DB 3, 56, 6, 0
T2_SAP    DB 4, 59, 5, 1 

L2_DIK    DB 13, 52, 5, 1
L2_YAT    DB 17, 49, 3, 0

Z_V1      DB 8, 42, 4, 1    
Z_H1      DB 8, 38, 4, 0    
Z_V2      DB 4, 38, 4, 1    

;hedef verileri
T_X       DB 70     
T_Y       DB 12     
T_HP      DB 6      

; Tank ve Mermi Degiskenleri
X         DB 10
Y         DB 10
OLDX      DB 10
OLDY      DB 10
DIR       DB '^'


AMMO      DB 20
B_X       DB 0
B_Y       DB 0
B_A       DB 0      
B_DIR     DB '^'

; Frame Sinirlari
TOP       EQU 2
LEFT      EQU 2
RIGHT     EQU 76
BOTTOM    EQU 22

; OYUNU SIFIRLAMA VE BASLATMA NOKTASI

BASLAT:
RESTART_POINT:
    MOV AMMO, 20
    MOV T_HP, 6
    MOV X, 10
    MOV Y, 10
    MOV B_A, 0
    MOV DIR, '^'

    ; Ekrani temizle
    MOV AX, 0003h
    INT 10h

    ; Haritayi çciz
    CALL CIZ_HARITA

; ANA OYUN DONGUSU

GAME_LOOP:
    ;hedef oldu mu
    CMP T_HP, 0
    JLE MENU_SCREEN
    
    ; Mermi bitti mi kontrol
    CMP AMMO, 0
    JNE DEVAM
    CMP B_A, 0
    JE MENU_SCREEN   

DEVAM:
 
    MOV AH, 02h
    MOV DH, 0
    MOV DL, 0
    MOV BH, 0
    INT 10h
    MOV AL, AMMO
    CALL YAZDIR_SAYI

    MOV AH, 02h
    MOV DH, 1
    MOV DL, 0
    INT 10h
    MOV AL, T_HP
    CALL YAZDIR_SAYI

    ;Hedef cizimi
    MOV AH, 02h
    MOV DH, T_Y
    MOV DL, T_X
    INT 10h
    MOV AH, 0Eh
    MOV AL, 2      
    INT 10h

    ;klavye tus kontrolu
    MOV AH, 01h
    INT 16h
    JZ UPDATE_BULLET 
    
    MOV AH, 00h
    INT 16h
    
    MOV BL, X
    MOV OLDX, BL
    MOV BL, Y
    MOV OLDY, BL

    CMP AL, 'w'
    JE MOVE_UP
    CMP AL, 's'
    JE MOVE_DOWN
    CMP AL, 'a'
    JE MOVE_LEFT
    CMP AL, 'd'
    JE MOVE_RIGHT
    CMP AL, ' '
    JE FIRE_BULLET
    JMP UPDATE_BULLET

MOVE_UP:
    MOV DIR, '^'
    MOV DH, Y
    DEC DH
    MOV DL, X
    CALL CHECK_ENGEL
    JC UPDATE_BULLET
    DEC Y
    JMP SIL_TANK
MOVE_DOWN:
    MOV DIR, 'v'
    MOV DH, Y
    INC DH
    MOV DL, X
    CALL CHECK_ENGEL
    JC UPDATE_BULLET
    INC Y
    JMP SIL_TANK
MOVE_LEFT:
    MOV DIR, '<'
    MOV DH, Y
    MOV DL, X
    DEC DL
    CALL CHECK_ENGEL
    JC UPDATE_BULLET
    DEC X
    JMP SIL_TANK
MOVE_RIGHT:
    MOV DIR, '>'
    MOV DH, Y
    MOV DL, X
    INC DL
    CALL CHECK_ENGEL
    JC UPDATE_BULLET
    INC X
    JMP SIL_TANK
FIRE_BULLET:
    CMP B_A, 1
    JE UPDATE_BULLET
    CMP AMMO, 0
    JE UPDATE_BULLET
    DEC AMMO
    MOV AL, X
    MOV B_X, AL
    MOV AL, Y
    MOV B_Y, AL
    MOV AL, DIR
    MOV B_DIR, AL
    MOV B_A, 1
    JMP UPDATE_BULLET

SIL_TANK:
    MOV AH, 02h
    MOV DH, OLDY
    MOV DL, OLDX
    MOV BH, 0
    INT 10h
    MOV AH, 0Eh
    MOV AL, ' '
    INT 10h

;mermi hareketi
UPDATE_BULLET:
    CMP B_A, 0
    JE TANK_CIZ
    
    MOV AH, 02h
    MOV DH, B_Y
    MOV DL, B_X
    MOV BH, 0
    INT 10h
    MOV AH, 0Eh
    MOV AL, ' '
    INT 10h

    CMP B_DIR, '^'
    JE B_YUKARI
    CMP B_DIR, 'v'
    JE B_ASAGI
    CMP B_DIR, '<'
    JE B_SOL
    INC B_X
    JMP B_KONTROL
B_YUKARI:
    DEC B_Y
    JMP B_KONTROL
B_ASAGI:
    INC B_Y
    JMP B_KONTROL
B_SOL:
    DEC B_X

B_KONTROL:
    MOV AL, B_X
    CMP AL, T_X
    JNE B_ENGEL_KONTROL
    MOV AL, B_Y
    CMP AL, T_Y
    JNE B_ENGEL_KONTROL
    
    DEC T_HP
    MOV B_A, 0
    JMP TANK_CIZ

B_ENGEL_KONTROL:
    MOV DH, B_Y
    MOV DL, B_X
    CALL CHECK_ENGEL
    JC B_KAPAT
    
    MOV AH, 02h
    MOV DH, B_Y
    MOV DL, B_X
    INT 10h
    MOV AH, 0Eh
    MOV AL, '*'
    INT 10h
    JMP TANK_CIZ

B_KAPAT:
    MOV B_A, 0

TANK_CIZ:
    MOV AH, 02h
    MOV DH, Y
    MOV DL, X
    MOV BH, 0
    INT 10h
    MOV AL, DIR
    MOV AH, 0Eh
    INT 10h

;oyun hizi
    MOV CX, 00h
    MOV DX, 4500h
    MOV AH, 86h
    INT 15h
    JMP GAME_LOOP

;menu ekrani
MENU_SCREEN:
    MOV AX, 03h
    INT 10h

    ; Ortala
    MOV AH, 02h
    MOV DH, 12
    MOV DL, 27
    MOV BH, 0
    INT 10h

    MOV AL, 'Y'
    CALL PRINT_CHAR
    MOV AL, 'e'
    CALL PRINT_CHAR
    MOV AL, 'n'
    CALL PRINT_CHAR
    MOV AL, 'i'
    CALL PRINT_CHAR
    MOV AL, ' '
    CALL PRINT_CHAR
    MOV AL, 'o'
    CALL PRINT_CHAR
    MOV AL, 'y'
    CALL PRINT_CHAR
    MOV AL, 'u'
    CALL PRINT_CHAR
    MOV AL, 'n'
    CALL PRINT_CHAR
    MOV AL, ' '
    CALL PRINT_CHAR
    MOV AL, 'i'
    CALL PRINT_CHAR
    MOV AL, 'c'
    CALL PRINT_CHAR
    MOV AL, 'i'
    CALL PRINT_CHAR
    MOV AL, 'n'
    CALL PRINT_CHAR
    MOV AL, ' '
    CALL PRINT_CHAR
    MOV AL, '1'
    CALL PRINT_CHAR
    
    
    MOV AL, 39      ;tirnak isareti 
    CALL PRINT_CHAR
    
    MOV AL, 'e'
    CALL PRINT_CHAR
    MOV AL, ' '
    CALL PRINT_CHAR
    MOV AL, 't'
    CALL PRINT_CHAR
    MOV AL, 'i'
    CALL PRINT_CHAR
    MOV AL, 'k'
    CALL PRINT_CHAR
    MOV AL, 'l'
    CALL PRINT_CHAR
    MOV AL, 'a'
    CALL PRINT_CHAR
    MOV AL, 'y'
    CALL PRINT_CHAR
    MOV AL, 'i'
    CALL PRINT_CHAR
    MOV AL, 'n'
    CALL PRINT_CHAR

WAIT_KEY:
    MOV AH, 00h
    INT 16h
    CMP AL, '1'
    JE RESTART_POINT
    JMP WAIT_KEY

PRINT_CHAR:
    MOV AH, 0Eh
    INT 10h
    RET
;Fonksiyonlar

YAZDIR_SAYI:
    MOV AH, 0
    MOV BL, 10
    DIV BL
    MOV CL, AH
    ADD AL, 48
    MOV AH, 0Eh
    INT 10h
    MOV AL, CL
    ADD AL, 48
    INT 10h
    RET

CHECK_ENGEL:
    MOV AH, 02h
    XOR BH, BH
    INT 10h
    MOV AH, 08h
    INT 10h
    CMP AL, '#'
    JE ENGEL_VAR
    CMP AL, '+'
    JE ENGEL_VAR
    CLC
    RET
ENGEL_VAR:
    STC
    RET

CIZ_HARITA:
    MOV DH, TOP
    MOV DL, LEFT
H_UST:
    MOV AH, 02h
    INT 10h
    MOV AL, '#'
    MOV AH, 0Eh
    INT 10h
    INC DL
    CMP DL, RIGHT
    JLE H_UST
    
    MOV DL, RIGHT
H_SAG:
    MOV AH, 02h
    INT 10h
    MOV AL, '#'
    MOV AH, 0Eh
    INT 10h
    INC DH
    CMP DH, BOTTOM
    JLE H_SAG
    
    MOV DH, BOTTOM
H_ALT:
    MOV AH, 02h
    INT 10h
    MOV AL, '#'
    MOV AH, 0Eh
    INT 10h
    DEC DL
    CMP DL, LEFT
    JGE H_ALT
    
    MOV DL, LEFT
H_SOL:
    MOV AH, 02h
    INT 10h
    MOV AL, '#'
    MOV AH, 0Eh
    INT 10h
    DEC DH
    CMP DH, TOP
    JGE H_SOL
    
    ;engellerin cizimi

    LEA SI, T1_UST
    CALL CIZ_OBJ
    
    LEA SI, T1_SAP
    CALL CIZ_OBJ
    
    LEA SI, L1_DIK
    CALL CIZ_OBJ
    
    LEA SI, L1_YAT
    CALL CIZ_OBJ  
    
    LEA SI, RT_TABAN
    CALL CIZ_OBJ 
    
    LEA SI, RT_SAP
    CALL CIZ_OBJ
    
    LEA SI, T2_UST
    CALL CIZ_OBJ
    
    LEA SI, T2_SAP
    CALL CIZ_OBJ
    
    LEA SI, L2_DIK
    CALL CIZ_OBJ 
    
    LEA SI, L2_YAT
    CALL CIZ_OBJ
    
    LEA SI, Z_V1
    CALL CIZ_OBJ
    
    LEA SI, Z_H1
    CALL CIZ_OBJ 
    
    LEA SI, Z_V2
    CALL CIZ_OBJ
    RET

CIZ_OBJ:
    MOV DH, [SI]
    ADD DH, TOP
    MOV DL, [SI+1]
    ADD DL, LEFT
    MOV CL, [SI+2]
    MOV CH, 0
    MOV BH, [SI+3]
OBJ_D:
    PUSH CX
    MOV AH, 02h
    PUSH BX
    MOV BH, 0
    INT 10h
    POP BX
    MOV AL, '+'
    MOV AH, 0Eh
    INT 10h
    CMP BH, 0
    JE O_YATAY
    INC DH
    JMP O_SON
O_YATAY:
    INC DL
O_SON:
    POP CX
    LOOP OBJ_D
    RET