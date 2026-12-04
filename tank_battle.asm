ORG 100h

JMP START_GAME

; ==========================================================
; MODERN ARENA HARITA MATRISI (75 Sutun x 21 Satir)
; 'W' = Kalin Dis Duvar (ASCII 219 - Parlak Kirmizi)
; 'B' = Acik Uclu Taktiksel Tugla Siperler (ASCII 177 - Parlak Sari)
; ==========================================================
MAP_ROWS    EQU 21
MAP_COLS    EQU 75

MAP_DATA    DB 'WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW' ; 0
            DB 'W                                                                         W' ; 1
            DB 'W     BBBBBB                                                   BBBBBB     W' ; 2
            DB 'W     B                                                             B     W' ; 3
            DB 'W                                                                         W' ; 4
            DB 'W                BBBBBBB                           BBBBBBB                W' ; 5
            DB 'W                                                                         W' ; 6
            DB 'W           B                        B                        B           W' ; 7
            DB 'W           B                        B                        B           W' ; 8
            DB 'W           B                                                 B           W' ; 9
            DB 'W                    BBBB                         BBBB                    W' ; 10
            DB 'W           B                                                 B           W' ; 11
            DB 'W           B                        B                        B           W' ; 12
            DB 'W           B                        B                        B           W' ; 13
            DB 'W                                                                         W' ; 14
            DB 'W                BBBBBBB                           BBBBBBB                W' ; 15
            DB 'W                                                                         W' ; 16
            DB 'W     B                                                             B     W' ; 17
            DB 'W     BBBBBB                                                   BBBBBB     W' ; 18
            DB 'W                                                                         W' ; 19
            DB 'WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW' ; 20

; ==========================================================
; DEGISKENLER VE SABITLER
; ==========================================================
TOP         EQU 2
LEFT        EQU 2

; Oyuncu Tank Degiskenleri
P_X         DB 8
P_Y         DB 12
P_DIR       DB '>'
P_HP        DB 3
AMMO        DB 25
SCORE       DB 0
HIGH_SCORE  DB 0
NEW_REC     DB 0

; Dosya Islemleri (Kalici Rekor Kaydi)
HS_FILE     DB 'HIGHSCOR.DAT', 0
F_HANDLE    DW 0

; Oyuncu Mermisi
B_X         DB 0
B_Y         DB 0
B_ACT       DB 0
B_DIR       DB '>'

; Dusman Tank Degiskenleri
E_X         DB 68
E_Y         DB 12
E_DIR       DB 'w'
E_HP        DB 5
E_TMR       DB 0
E_STP       DB 0
SEED        DB 17

; Dusman Mermisi
EB_X        DB 0
EB_Y        DB 0
EB_ACT      DB 0
EB_DIR      DB '<'

; Arayuz Metinleri (0 ile sonlandirilmis)
STR_TITLE   DB '======== 8086 TANK SAVASI PRO ========', 0
STR_HOW     DB '--- NASIL OYNANIR & PUANLAMA ---', 0
STR_INS1    DB '* Kontroller  : [W A S D] Yonler | [SPACE] Ates | [ESC] Cikis', 0
STR_INS2    DB '* Puan Sistemi: Isabet (+20) | Havada Mermi Vurma (+5)', 0
STR_INS3    DB '* Zafer Bonusu: Kalan Her Can (+10) | Kalan Her Mermi (+2)', 0
STR_START   DB 'Oyuna baslamak icin herhangi bir tusa basin...', 0

STR_HP      DB 'CAN:', 0
STR_AM      DB 'MERMI:', 0
STR_EN      DB 'HEDEF:', 0
STR_SC      DB 'SKOR:', 0
STR_HI      DB 'REKOR:', 0

STR_WIN     DB 'TEBRIKLER! DUSMAN TANKI IMHA EDILDI!', 0
STR_LOSE    DB 'OYUN BITTI! TANKIN IMHA OLDU VEYA MERMIN BITTI.', 0
STR_FIN     DB 'TOPLAM SKOR : ', 0
STR_BST     DB 'EN YUKSEK   : ', 0
STR_REC     DB '*** TEBRIKLER! YENI REKOR KIRILDI! ***', 0
STR_RET     DB 'Tekrar oynamak icin [1], cikis icin [ESC] tusuna basin.', 0

; ==========================================================
; BASLANGIC EKRANI (NASIL OYNANIR & REKOR YUKLEME)
; ==========================================================
START_GAME:
    CALL LOAD_HIGH_SCORE

    MOV AX, 0003h
    INT 10h
    CALL HIDE_CURSOR

    MOV DH, 4
    MOV DL, 21
    MOV BL, 0Ah
    LEA SI, STR_TITLE
    CALL PRINT_STR

    MOV DH, 7
    MOV DL, 24
    MOV BL, 0Eh
    LEA SI, STR_HOW
    CALL PRINT_STR

    MOV DH, 9
    MOV DL, 7
    MOV BL, 0Fh
    LEA SI, STR_INS1
    CALL PRINT_STR

    MOV DH, 11
    MOV DL, 7
    MOV BL, 0Bh
    LEA SI, STR_INS2
    CALL PRINT_STR

    MOV DH, 13
    MOV DL, 7
    MOV BL, 0Ah
    LEA SI, STR_INS3
    CALL PRINT_STR

    MOV DH, 15
    MOV DL, 31
    MOV BL, 0Eh
    LEA SI, STR_BST
    CALL PRINT_STR

    MOV DH, 15
    MOV DL, 45
    MOV BL, 0Fh
    MOV AL, HIGH_SCORE
    CALL PRINT_3D

    MOV DH, 19
    MOV DL, 18
    MOV BL, 0Ah
    LEA SI, STR_START
    CALL PRINT_STR

    MOV AH, 00h
    INT 16h

; ==========================================================
; OYUN SIFIRLAMA VE HARITA KURULUMU
; ==========================================================
RESTART_POINT:
    MOV AMMO, 25
    MOV P_HP, 3
    MOV E_HP, 5
    MOV SCORE, 0
    MOV NEW_REC, 0

    MOV P_X, 8
    MOV P_Y, 12
    MOV P_DIR, '>'
    MOV B_ACT, 0

    MOV E_X, 68
    MOV E_Y, 12
    MOV E_DIR, 'w'
    MOV EB_ACT, 0
    MOV E_TMR, 0
    MOV E_STP, 0

    MOV AX, 0003h
    INT 10h
    CALL HIDE_CURSOR
    CALL FLUSH_KEYS
    CALL DRAW_MAP
    CALL INIT_HUD

; ==========================================================
; ANA OYUN DONGUSU (UZAK ZIPLAMA KORUMALI)
; ==========================================================
GAME_LOOP:
    CMP E_HP, 0
    JG CHK_PHP
    JMP WIN_SCREEN

CHK_PHP:
    CMP P_HP, 0
    JG CHK_AMMO
    JMP LOSE_SCREEN

CHK_AMMO:
    CMP AMMO, 0
    JNE LOOP_BODY
    CMP B_ACT, 0
    JNE LOOP_BODY
    JMP LOSE_SCREEN

LOOP_BODY:
    CALL UPDATE_HUD
    CALL PLAYER_INPUT
    CALL MOVE_P_BULLET
    CALL ENEMY_AI
    CALL MOVE_E_BULLET
    CALL DRAW_TANKS
    JMP GAME_LOOP

; ==========================================================
; OYUNCU GIRDI VE HAREKET KONTROLU
; ==========================================================
PLAYER_INPUT:
    XOR BL, BL
READ_KEYS:
    MOV AH, 06h
    MOV DL, 0FFh
    INT 21h
    JZ DO_KEY
    MOV BL, AL
    JMP READ_KEYS

DO_KEY:
    CMP BL, 0
    JE PI_RET
    MOV AL, BL
    ADD SEED, AL

    CMP AL, 27
    JNE CHK_W
    JMP EXIT_DOS

CHK_W:
    CMP AL, 'w'
    JE P_UP
    CMP AL, 'W'
    JE P_UP
    CMP AL, 's'
    JE P_DOWN
    CMP AL, 'S'
    JE P_DOWN
    CMP AL, 'a'
    JE P_LEFT
    CMP AL, 'A'
    JE P_LEFT
    CMP AL, 'd'
    JE P_RIGHT
    CMP AL, 'D'
    JE P_RIGHT
    CMP AL, ' '
    JE P_FIRE
PI_RET:
    RET

P_UP:
    MOV P_DIR, '^'
    MOV DH, P_Y
    DEC DH
    MOV DL, P_X
    CALL CHECK_COL
    JC PI_RET
    CALL ERASE_P
    DEC P_Y
    RET

P_DOWN:
    MOV P_DIR, 'v'
    MOV DH, P_Y
    INC DH
    MOV DL, P_X
    CALL CHECK_COL
    JC PI_RET
    CALL ERASE_P
    INC P_Y
    RET

P_LEFT:
    MOV P_DIR, '<'
    MOV DH, P_Y
    MOV DL, P_X
    DEC DL
    CALL CHECK_COL
    JC PI_RET
    CALL ERASE_P
    DEC P_X
    RET

P_RIGHT:
    MOV P_DIR, '>'
    MOV DH, P_Y
    MOV DL, P_X
    INC DL
    CALL CHECK_COL
    JC PI_RET
    CALL ERASE_P
    INC P_X
    RET

P_FIRE:
    CMP B_ACT, 1
    JE PI_RET
    CMP AMMO, 0
    JE PI_RET
    DEC AMMO
    MOV AL, P_X
    MOV B_X, AL
    MOV AL, P_Y
    MOV B_Y, AL
    MOV AL, P_DIR
    MOV B_DIR, AL
    MOV B_ACT, 1
    RET

ERASE_P:
    MOV DH, P_Y
    MOV DL, P_X
    MOV AL, ' '
    MOV BL, 07h
    CALL PUT_CHAR
    RET

FLUSH_KEYS:
    MOV AH, 06h
    MOV DL, 0FFh
    INT 21h
    JNZ FLUSH_KEYS
    RET

; ==========================================================
; OYUNCU MERMISI + HAVADA MERMI CARPISMASI
; ==========================================================
MOVE_P_BULLET:
    CMP B_ACT, 0
    JE MPB_RET

    MOV AL, B_X
    CMP AL, P_X
    JNE MPB_CLR
    MOV AL, B_Y
    CMP AL, P_Y
    JE MPB_STEP
MPB_CLR:
    MOV DH, B_Y
    MOV DL, B_X
    MOV AL, ' '
    MOV BL, 07h
    CALL PUT_CHAR

MPB_STEP:
    CMP B_DIR, '^'
    JE MPB_U
    CMP B_DIR, 'v'
    JE MPB_D
    CMP B_DIR, '<'
    JE MPB_L
    INC B_X
    JMP MPB_CHK
MPB_U:
    DEC B_Y
    JMP MPB_CHK
MPB_D:
    INC B_Y
    JMP MPB_CHK
MPB_L:
    DEC B_X

MPB_CHK:
    CMP EB_ACT, 1
    JNE MPB_ENEMY
    MOV AL, B_Y
    CMP AL, EB_Y
    JNE MPB_ENEMY
    MOV AL, B_X
    CMP AL, EB_X
    JE MPB_CLASH
    INC AL
    CMP AL, EB_X
    JE MPB_CLASH
    JMP MPB_ENEMY

MPB_CLASH:
    CALL KILL_BOTH_BULLETS
    RET

MPB_ENEMY:
    MOV AL, B_X
    CMP AL, E_X
    JNE MPB_WALL
    MOV AL, B_Y
    CMP AL, E_Y
    JNE MPB_WALL
    DEC E_HP
    ADD SCORE, 20
    MOV B_ACT, 0
    RET

MPB_WALL:
    MOV DH, B_Y
    MOV DL, B_X
    CALL CHECK_COL
    JC MPB_OFF

    MOV DH, B_Y
    MOV DL, B_X
    MOV AL, '*'
    MOV BL, 0Bh
    CALL PUT_CHAR
    RET

MPB_OFF:
    MOV B_ACT, 0
MPB_RET:
    RET

; ==========================================================
; DUSMAN YAPAY ZEKASI (4 YONLU DEVRİYE + GORUS HATTI)
; ==========================================================
ENEMY_AI:
    INC E_TMR
    CMP E_TMR, 4
    JL E_FIRE_CHK
    MOV E_TMR, 0

    INC E_STP
    CMP E_STP, 8
    JL E_MOVE
    MOV E_STP, 0

    MOV AL, SEED
    ADD AL, E_X
    ADD AL, E_Y
    ADD AL, P_X
    ADD AL, 3
    MOV SEED, AL

    AND AL, 03h
    CMP AL, 0
    JE E_SET_W
    CMP AL, 1
    JE E_SET_A
    CMP AL, 2
    JE E_SET_S
    MOV E_DIR, 'd'
    JMP E_MOVE
E_SET_W:
    MOV E_DIR, 'w'
    JMP E_MOVE
E_SET_A:
    MOV E_DIR, 'a'
    JMP E_MOVE
E_SET_S:
    MOV E_DIR, 's'

E_MOVE:
    CMP E_DIR, 'w'
    JE E_MU
    CMP E_DIR, 's'
    JE E_MD
    CMP E_DIR, 'a'
    JE E_ML
    JMP E_MR

E_MU:
    MOV DH, E_Y
    DEC DH
    MOV DL, E_X
    CALL CHECK_COL
    JC E_ROT
    CALL ERASE_E
    DEC E_Y
    JMP E_FIRE_CHK

E_MD:
    MOV DH, E_Y
    INC DH
    MOV DL, E_X
    CALL CHECK_COL
    JC E_ROT
    CALL ERASE_E
    INC E_Y
    JMP E_FIRE_CHK

E_ML:
    MOV DH, E_Y
    MOV DL, E_X
    DEC DL
    CALL CHECK_COL
    JC E_ROT
    CALL ERASE_E
    DEC E_X
    JMP E_FIRE_CHK

E_MR:
    MOV DH, E_Y
    MOV DL, E_X
    INC DL
    CALL CHECK_COL
    JC E_ROT
    CALL ERASE_E
    INC E_X
    JMP E_FIRE_CHK

E_ROT:
    MOV E_STP, 0
    CMP E_DIR, 'w'
    JE R_D
    CMP E_DIR, 'd'
    JE R_S
    CMP E_DIR, 's'
    JE R_A
    MOV E_DIR, 'w'
    JMP E_FIRE_CHK
R_D:
    MOV E_DIR, 'd'
    JMP E_FIRE_CHK
R_S:
    MOV E_DIR, 's'
    JMP E_FIRE_CHK
R_A:
    MOV E_DIR, 'a'

E_FIRE_CHK:
    CMP EB_ACT, 1
    JE E_RET

    MOV AL, E_Y
    SUB AL, P_Y
    CMP AL, 2
    JG E_V_AIM
    CMP AL, -2
    JL E_V_AIM
    MOV AL, P_X
    CMP AL, E_X
    JL EF_L
    JMP EF_R

E_V_AIM:
    MOV AL, E_X
    SUB AL, P_X
    CMP AL, 2
    JG E_RET
    CMP AL, -2
    JL E_RET
    MOV AL, P_Y
    CMP AL, E_Y
    JL EF_U
    JMP EF_D

EF_L:
    MOV DH, E_Y
    MOV DL, E_X
    DEC DL
    CALL CHECK_COL
    JC E_RET
    MOV EB_DIR, '<'
    MOV EB_X, DL
    MOV EB_Y, DH
    MOV EB_ACT, 1
    RET

EF_R:
    MOV DH, E_Y
    MOV DL, E_X
    INC DL
    CALL CHECK_COL
    JC E_RET
    MOV EB_DIR, '>'
    MOV EB_X, DL
    MOV EB_Y, DH
    MOV EB_ACT, 1
    RET

EF_U:
    MOV DH, E_Y
    DEC DH
    MOV DL, E_X
    CALL CHECK_COL
    JC E_RET
    MOV EB_DIR, '^'
    MOV EB_X, DL
    MOV EB_Y, DH
    MOV EB_ACT, 1
    RET

EF_D:
    MOV DH, E_Y
    INC DH
    MOV DL, E_X
    CALL CHECK_COL
    JC E_RET
    MOV EB_DIR, 'v'
    MOV EB_X, DL
    MOV EB_Y, DH
    MOV EB_ACT, 1
E_RET:
    RET

ERASE_E:
    MOV DH, E_Y
    MOV DL, E_X
    MOV AL, ' '
    MOV BL, 07h
    CALL PUT_CHAR
    RET

; ==========================================================
; DUSMAN MERMISI + HAVADA MERMI CARPISMASI
; ==========================================================
MOVE_E_BULLET:
    CMP EB_ACT, 0
    JE MEB_RET

    MOV DH, EB_Y
    MOV DL, EB_X
    MOV AL, ' '
    MOV BL, 07h
    CALL PUT_CHAR

    CMP EB_DIR, '^'
    JE MEB_U
    CMP EB_DIR, 'v'
    JE MEB_D
    CMP EB_DIR, '>'
    JE MEB_R
    DEC EB_X
    JMP MEB_CHK
MEB_U:
    DEC EB_Y
    JMP MEB_CHK
MEB_D:
    INC EB_Y
    JMP MEB_CHK
MEB_R:
    INC EB_X

MEB_CHK:
    CMP B_ACT, 1
    JNE MEB_PLY
    MOV AL, EB_Y
    CMP AL, B_Y
    JNE MEB_PLY
    MOV AL, EB_X
    CMP AL, B_X
    JE MEB_CLASH
    DEC AL
    CMP AL, B_X
    JE MEB_CLASH
    JMP MEB_PLY

MEB_CLASH:
    CALL KILL_BOTH_BULLETS
    RET

MEB_PLY:
    MOV AL, EB_X
    CMP AL, P_X
    JNE MEB_WALL
    MOV AL, EB_Y
    CMP AL, P_Y
    JNE MEB_WALL
    DEC P_HP
    MOV EB_ACT, 0
    RET

MEB_WALL:
    MOV DH, EB_Y
    MOV DL, EB_X
    CALL CHECK_COL
    JC MEB_OFF

    CMP EB_DIR, '^'
    JE MEB_V
    CMP EB_DIR, 'v'
    JE MEB_V
    MOV AL, '-'
    JMP MEB_PUT
MEB_V:
    MOV AL, '|'
MEB_PUT:
    MOV DH, EB_Y
    MOV DL, EB_X
    MOV BL, 0Ch
    CALL PUT_CHAR
    RET

MEB_OFF:
    MOV EB_ACT, 0
MEB_RET:
    RET

KILL_BOTH_BULLETS:
    MOV DH, B_Y
    MOV DL, B_X
    MOV AL, ' '
    MOV BL, 07h
    CALL PUT_CHAR

    MOV DH, EB_Y
    MOV DL, EB_X
    MOV AL, ' '
    MOV BL, 07h
    CALL PUT_CHAR

    MOV B_ACT, 0
    MOV EB_ACT, 0
    ADD SCORE, 5
    RET

; ==========================================================
; VARLIKLAR VE HUD PANELI
; ==========================================================
DRAW_TANKS:
    MOV DH, P_Y
    MOV DL, P_X
    MOV AL, P_DIR
    MOV BL, 0Ah
    CALL PUT_CHAR

    MOV DH, E_Y
    MOV DL, E_X
    MOV AL, 'H'
    MOV BL, 0Ch
    CALL PUT_CHAR
    RET

INIT_HUD:
    MOV DH, 0
    MOV DL, 2
    MOV BL, 0Ah
    LEA SI, STR_HP
    CALL PRINT_STR

    MOV DH, 0
    MOV DL, 12
    MOV BL, 0Bh
    LEA SI, STR_AM
    CALL PRINT_STR

    MOV DH, 0
    MOV DL, 24
    MOV BL, 0Ch
    LEA SI, STR_EN
    CALL PRINT_STR

    MOV DH, 0
    MOV DL, 40
    MOV BL, 0Eh
    LEA SI, STR_SC
    CALL PRINT_STR

    MOV DH, 0
    MOV DL, 55
    MOV BL, 0Dh
    LEA SI, STR_HI
    CALL PRINT_STR
    RET

UPDATE_HUD:
    MOV DH, 0
    MOV DL, 7
    MOV CL, 3
    MOV CH, P_HP
PHP_LOOP:
    CMP CH, 0
    JLE PHP_EMP
    MOV AL, 3
    MOV BL, 0Ch
    DEC CH
    JMP PHP_PUT
PHP_EMP:
    MOV AL, ' '
    MOV BL, 07h
PHP_PUT:
    PUSH CX
    CALL PUT_CHAR
    POP CX
    INC DL
    DEC CL
    JNZ PHP_LOOP

    MOV DH, 0
    MOV DL, 19
    MOV BL, 0Fh
    MOV AL, AMMO
    CALL PRINT_3D

    MOV DH, 0
    MOV DL, 31
    MOV CL, 5
    MOV CH, E_HP
EHP_LOOP:
    CMP CH, 0
    JLE EHP_EMP
    MOV AL, 254
    MOV BL, 0Ch
    DEC CH
    JMP EHP_PUT
EHP_EMP:
    MOV AL, 250
    MOV BL, 08h
EHP_PUT:
    PUSH CX
    CALL PUT_CHAR
    POP CX
    INC DL
    DEC CL
    JNZ EHP_LOOP

    MOV AL, SCORE
    CMP AL, HIGH_SCORE
    JLE NO_LIVE_REC
    MOV HIGH_SCORE, AL
    MOV NEW_REC, 1
NO_LIVE_REC:

    MOV DH, 0
    MOV DL, 46
    MOV BL, 0Fh
    MOV AL, SCORE
    CALL PRINT_3D

    MOV DH, 0
    MOV DL, 62
    MOV BL, 0Fh
    MOV AL, HIGH_SCORE
    CALL PRINT_3D
    RET

; ==========================================================
; SONUC EKRANLARI & BONUS & REKOR KAYDI
; ==========================================================
WIN_SCREEN:
    MOV AL, P_HP
    MOV BL, 10
    MUL BL
    ADD SCORE, AL

    MOV AL, AMMO
    MOV BL, 2
    MUL BL
    ADD SCORE, AL

    CMP SCORE, 250
    JBE WIN_REC
    MOV SCORE, 250

WIN_REC:
    CALL SAVE_HIGH_SCORE

    MOV AX, 0003h
    INT 10h
    CALL HIDE_CURSOR
    CALL FLUSH_KEYS

    MOV DH, 7
    MOV DL, 20
    MOV BL, 0Ah
    LEA SI, STR_WIN
    CALL PRINT_STR
    JMP END_COMMON

LOSE_SCREEN:
    CALL SAVE_HIGH_SCORE

    MOV AX, 0003h
    INT 10h
    CALL HIDE_CURSOR
    CALL FLUSH_KEYS

    MOV DH, 7
    MOV DL, 16
    MOV BL, 0Ch
    LEA SI, STR_LOSE
    CALL PRINT_STR

END_COMMON:
    MOV DH, 10
    MOV DL, 30
    MOV BL, 0Eh
    LEA SI, STR_FIN
    CALL PRINT_STR

    MOV DH, 10
    MOV DL, 44
    MOV BL, 0Fh
    MOV AL, SCORE
    CALL PRINT_3D

    MOV DH, 12
    MOV DL, 30
    MOV BL, 0Dh
    LEA SI, STR_BST
    CALL PRINT_STR

    MOV DH, 12
    MOV DL, 44
    MOV BL, 0Fh
    MOV AL, HIGH_SCORE
    CALL PRINT_3D

    CMP NEW_REC, 1
    JNE SKIP_REC
    MOV DH, 14
    MOV DL, 20
    MOV BL, 0Ah
    LEA SI, STR_REC
    CALL PRINT_STR

SKIP_REC:
    MOV DH, 17
    MOV DL, 13
    MOV BL, 0Fh
    LEA SI, STR_RET
    CALL PRINT_STR

WAIT_END:
    MOV AH, 00h
    INT 16h
    CMP AL, '1'
    JNE CHK_END_ESC
    JMP RESTART_POINT
CHK_END_ESC:
    CMP AL, 27
    JE EXIT_DOS
    JMP WAIT_END

EXIT_DOS:
    MOV AX, 0003h
    INT 10h
    MOV AX, 4C00h
    INT 21h

; ==========================================================
; DOSYA SISTEMI ILE KALICI REKOR (HIGHSCOR.DAT)
; ==========================================================
LOAD_HIGH_SCORE:
    MOV AH, 3Dh
    MOV AL, 0
    LEA DX, HS_FILE
    INT 21h
    JC LHS_NONE

    MOV F_HANDLE, AX
    MOV BX, AX
    MOV AH, 3Fh
    MOV CX, 1
    LEA DX, HIGH_SCORE
    INT 21h

    MOV AH, 3Eh
    MOV BX, F_HANDLE
    INT 21h
    RET
LHS_NONE:
    MOV HIGH_SCORE, 0
    RET

SAVE_HIGH_SCORE:
    MOV AL, SCORE
    CMP AL, HIGH_SCORE
    JB SHS_RET
    MOV HIGH_SCORE, AL

    MOV AH, 3Ch
    MOV CX, 0
    LEA DX, HS_FILE
    INT 21h
    JC SHS_RET

    MOV F_HANDLE, AX
    MOV BX, AX
    MOV AH, 40h
    MOV CX, 1
    LEA DX, HIGH_SCORE
    INT 21h

    MOV AH, 3Eh
    MOV BX, F_HANDLE
    INT 21h
SHS_RET:
    RET

; ==========================================================
; ANINDA HARITA CIZIMI (0B800h VIDEO BELLEGI)
; ==========================================================
DRAW_MAP:
    MOV AX, 0B800h
    MOV ES, AX

    LEA SI, MAP_DATA
    MOV DH, TOP
    MOV CH, MAP_ROWS

MAP_ROW_LP:
    MOV AL, DH
    MOV BL, 80
    MUL BL
    ADD AX, LEFT
    SHL AX, 1
    MOV DI, AX

    MOV CL, MAP_COLS

MAP_COL_LP:
    MOV AL, [SI]
    CMP AL, ' '
    JE MAP_SPACE
    CMP AL, 'W'
    JE MAP_WALL

    MOV AL, 177
    MOV AH, 0Eh
    MOV ES:[DI], AX
    JMP MAP_NEXT

MAP_WALL:
    MOV AL, 219
    MOV AH, 0Ch
    MOV ES:[DI], AX
    JMP MAP_NEXT

MAP_SPACE:
    MOV AX, 0720h
    MOV ES:[DI], AX

MAP_NEXT:
    INC SI
    ADD DI, 2
    DEC CL
    JNZ MAP_COL_LP

    INC DH
    DEC CH
    JNZ MAP_ROW_LP
    RET

; ==========================================================
; CARPISMA VE VIDEO BELLEGI FONKSIYONLARI
; ==========================================================
CHECK_COL:
    PUSH AX
    PUSH BX
    PUSH DX
    PUSH DI
    PUSH ES

    MOV AX, 0B800h
    MOV ES, AX

    MOV AL, DH
    MOV BL, 80
    MUL BL
    XOR DH, DH
    ADD AX, DX
    SHL AX, 1
    MOV DI, AX

    MOV AL, ES:[DI]

    POP ES
    POP DI
    POP DX
    POP BX

    CMP AL, 219
    JE COL_Y
    CMP AL, 177
    JE COL_Y
    CMP AL, 'H'
    JE COL_Y
    CMP AL, '^'
    JE COL_Y
    CMP AL, 'v'
    JE COL_Y
    CMP AL, '<'
    JE COL_Y
    CMP AL, '>'
    JE COL_Y

    POP AX
    CLC
    RET

COL_Y:
    POP AX
    STC
    RET

PUT_CHAR:
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH DI
    PUSH ES

    MOV CX, 0B800h
    MOV ES, CX
    MOV CL, AL
    MOV CH, BL

    MOV AL, DH
    MOV BL, 80
    MUL BL
    XOR DH, DH
    ADD AX, DX
    SHL AX, 1
    MOV DI, AX
    MOV ES:[DI], CX

    POP ES
    POP DI
    POP DX
    POP CX
    POP BX
    POP AX
    RET

PRINT_STR:
    MOV AL, [SI]
    CMP AL, 0
    JE PS_RET
    CALL PUT_CHAR
    INC DL
    INC SI
    JMP PRINT_STR
PS_RET:
    RET

PRINT_3D:
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX

    MOV AH, 0
    MOV CL, 100
    DIV CL
    MOV CH, AH
    ADD AL, 48
    CALL PUT_CHAR

    INC DL
    MOV AL, CH
    MOV AH, 0
    MOV CL, 10
    DIV CL
    MOV CH, AH
    ADD AL, 48
    CALL PUT_CHAR

    INC DL
    MOV AL, CH
    ADD AL, 48
    CALL PUT_CHAR

    POP DX
    POP CX
    POP BX
    POP AX
    RET

HIDE_CURSOR:
    MOV AH, 01h
    MOV CX, 2607h
    INT 10h
    RET
