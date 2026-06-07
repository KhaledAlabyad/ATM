.MODEL SMALL
.STACK 100H
.DATA
    ; Messages
    M1 DB "WELCOME TO ABC BANK $"
    M2 DB "PLEASE CHOOSE YOUR ROLE: $"
    M3 DB "1. USER $"
    M4 DB "2. BANK EMPLOYEE $"
    M5 DB "**************CUSTOMER*************$"
    M6 DB "**************BANK EMPLOYEE*************$"
    M7 DB "PLEASE ENTER YOUR ID (5 DIGITS):$"
    M8 DB "PLEASE ENTER YOUR PASSWORD (5 DIGITS):$"
    M9 DB "WE FOUND YOUR ACCOUNT$"
    M10 DB "INCORRECT INFORMATION$"
    M11 DB "ENTER USER ID TO CHECK BALANCE (5 DIGITS): $"
    M12 DB "1. WITHDRAW    2. DEPOSIT    3. CHECK BALANCE $" ; Updated menu
    M13 DB "4. EXIT $"                                       ; Updated menu option
    M14 DB "INSUFFICIENT AMOUNT$"
    M15 DB "CURRENT BALANCE IS --> $"
    M16 DB "ENTER WITHDRAWAL AMOUNT (MAX 9): $"
    M17 DB "DO YOU WANT TO CONTINUE ?  1.YES   2.NO $"
    M18 DB "Press any key to continue...$"
    M19 DB "ENTER DEPOSIT AMOUNT (MAX 9): $"               ; New message
    M20 DB "DEPOSIT SUCCESSFUL! $"                         ; New message
    M21 DB "MAXIMUM BALANCE LIMIT REACHED! $"              ; New message
    
    ; Storage for 5-digit input
    INPUT_BUFFER DB 6 DUP(0)  ; 5 chars + null terminator
    
    ; User data
    UID DB "12345", "23456", "34567", "45678", "56789"
    UPASS DB "11111", "22222", "33333", "44444", "55555"
    EID DB "98765", "87654", "76543", "65432", "54321"
    EPASS DB "99999", "88888", "77777", "66666", "55555"
    BALANCE DB 9, 8, 7, 6, 5
    MAX_BALANCE EQU 9  ; Maximum balance constant

.CODE
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX
    
    MAIN_FUNC:
        CALL CLEAR_SCREEN
        
        ; Display welcome message
        LEA DX, M1
        MOV AH, 9
        INT 21H
        CALL NEW_LINE
        
        LEA DX, M2
        MOV AH, 9
        INT 21H
        CALL NEW_LINE
        
        LEA DX, M3
        MOV AH, 9
        INT 21H
        CALL NEW_LINE
        
        LEA DX, M4
        MOV AH, 9
        INT 21H
        CALL NEW_LINE
        
        ; Get role selection
        MOV AH, 1
        INT 21H
        SUB AL, 30H
        
        CMP AL, 1
        JE USER
        CMP AL, 2
        JE EMP
        JMP MAIN_FUNC
        
    USER:
        CALL CLEAR_SCREEN
        LEA DX, M5
        MOV AH, 9
        INT 21H
        CALL NEW_LINE
        
        ; Get user ID
        LEA DX, M7
        MOV AH, 9
        INT 21H
        CALL GET_5_CHARS
        
        ; Verify ID
        MOV CX, 5
        MOV SI, 0
        
    CHECK_USER_ID:
        PUSH CX
        MOV CX, 5
        LEA DI, INPUT_BUFFER
        LEA BX, UID[SI]
        CALL COMPARE_STRINGS
        POP CX
        JE FOUND_USER_ID
        ADD SI, 5
        LOOP CHECK_USER_ID
        JMP ERROR_HANDLER
        
    FOUND_USER_ID:
        CALL NEW_LINE
        LEA DX, M8
        MOV AH, 9
        INT 21H
        CALL GET_5_CHARS
        
        ; Verify password
        PUSH SI
        MOV CX, 5
        LEA DI, INPUT_BUFFER
        LEA BX, UPASS[SI]
        CALL COMPARE_STRINGS
        POP SI
        JNE ERROR_HANDLER
        
    ACCOUNT_MENU:
        CALL CLEAR_SCREEN
        LEA DX, M12
        MOV AH, 9
        INT 21H
        CALL NEW_LINE
        LEA DX, M13
        MOV AH, 9
        INT 21H
        CALL NEW_LINE
        
        MOV AH, 1
        INT 21H
        SUB AL, 30H
        
        CMP AL, 1
        JE WITHDRAW
        CMP AL, 2
        JE DEPOSIT
        CMP AL, 3
        JE SHOW_BALANCE
        CMP AL, 4
        JE MAIN_FUNC
        JMP ACCOUNT_MENU
        
    WITHDRAW:
        CALL CLEAR_SCREEN
        LEA DX, M16
        MOV AH, 9
        INT 21H
        
        MOV AH, 1
        INT 21H
        SUB AL, 30H
        
        CMP AL, BALANCE[SI]
        JG INSUFFICIENT_FUNDS
        
        SUB BALANCE[SI], AL
        JMP SHOW_BALANCE
        
    DEPOSIT:
        CALL CLEAR_SCREEN
        LEA DX, M19
        MOV AH, 9
        INT 21H
        
        MOV AH, 1
        INT 21H
        SUB AL, 30H
        
        ; Check if deposit would exceed maximum balance
        MOV BL, BALANCE[SI]
        ADD BL, AL
        CMP BL, MAX_BALANCE
        JG BALANCE_LIMIT_EXCEEDED
        
        ; Perform deposit
        ADD BALANCE[SI], AL
        
        CALL CLEAR_SCREEN
        LEA DX, M20
        MOV AH, 9
        INT 21H
        CALL WAIT_KEY
        JMP SHOW_BALANCE
        
    BALANCE_LIMIT_EXCEEDED:
        CALL CLEAR_SCREEN
        LEA DX, M21
        MOV AH, 9
        INT 21H
        CALL WAIT_KEY
        JMP ACCOUNT_MENU
        
    INSUFFICIENT_FUNDS:
        CALL CLEAR_SCREEN
        LEA DX, M14
        MOV AH, 9
        INT 21H
        CALL WAIT_KEY
        JMP ACCOUNT_MENU
        
    SHOW_BALANCE:
        CALL CLEAR_SCREEN
        LEA DX, M15
        MOV AH, 9
        INT 21H
        
        MOV DL, BALANCE[SI]
        ADD DL, 30H
        MOV AH, 2
        INT 21H
        
        CALL WAIT_KEY
        JMP CONTINUE_PROMPT
        
    EMP:
        CALL CLEAR_SCREEN
        LEA DX, M6
        MOV AH, 9
        INT 21H
        CALL NEW_LINE
        
        ; Get employee ID
        LEA DX, M7
        MOV AH, 9
        INT 21H
        CALL GET_5_CHARS
        
        ; Verify employee ID
        MOV CX, 5
        MOV SI, 0
        
    CHECK_EMP_ID:
        PUSH CX
        MOV CX, 5
        LEA DI, INPUT_BUFFER
        LEA BX, EID[SI]
        CALL COMPARE_STRINGS
        POP CX
        JE FOUND_EMP_ID
        ADD SI, 5
        LOOP CHECK_EMP_ID
        JMP ERROR_HANDLER
        
    FOUND_EMP_ID:
        CALL NEW_LINE
        LEA DX, M8
        MOV AH, 9
        INT 21H
        CALL GET_5_CHARS
        
        ; Verify employee password
        PUSH SI
        MOV CX, 5
        LEA DI, INPUT_BUFFER
        LEA BX, EPASS[SI]
        CALL COMPARE_STRINGS
        POP SI
        JNE ERROR_HANDLER
        
    EMP_MENU:
        CALL CLEAR_SCREEN
        LEA DX, M11
        MOV AH, 9
        INT 21H
        CALL GET_5_CHARS
        
        ; Find user account
        MOV CX, 5
        XOR SI, SI
        
    CHECK_USER_BALANCE:
        PUSH CX
        MOV CX, 5
        LEA DI, INPUT_BUFFER
        LEA BX, UID[SI]
        CALL COMPARE_STRINGS
        POP CX
        JE SHOW_USER_BALANCE
        ADD SI, 5
        LOOP CHECK_USER_BALANCE
        JMP ERROR_HANDLER
        
    SHOW_USER_BALANCE:
        CALL CLEAR_SCREEN
        LEA DX, M15
        MOV AH, 9
        INT 21H
        
        MOV DL, BALANCE[SI]
        ADD DL, 30H
        MOV AH, 2
        INT 21H
        
        CALL WAIT_KEY
        JMP CONTINUE_PROMPT
        
    ERROR_HANDLER:
        CALL CLEAR_SCREEN
        LEA DX, M10
        MOV AH, 9
        INT 21H
        CALL WAIT_KEY
        
    CONTINUE_PROMPT:
        CALL CLEAR_SCREEN
        LEA DX, M17
        MOV AH, 9
        INT 21H
        CALL NEW_LINE
        
        MOV AH, 1
        INT 21H
        SUB AL, 30H
        
        CMP AL, 1
        JE MAIN_FUNC
        CMP AL, 2
        JE EXIT
        JMP CONTINUE_PROMPT
        
    EXIT:
        MOV AX, 4C00H
        INT 21H
        
MAIN ENDP

; Helper procedures remain the same
CLEAR_SCREEN PROC
    MOV AX, 0600H
    MOV BH, 07H
    MOV CX, 0000H
    MOV DX, 184FH
    INT 10H
    
    MOV AH, 02H
    MOV BH, 00H
    MOV DX, 0000H
    INT 10H
    RET
CLEAR_SCREEN ENDP

NEW_LINE PROC
    MOV DL, 0DH
    MOV AH, 2
    INT 21H
    MOV DL, 0AH
    MOV AH, 2
    INT 21H
    RET
NEW_LINE ENDP

GET_5_CHARS PROC
    PUSH SI
    PUSH CX
    
    MOV CX, 5
    LEA SI, INPUT_BUFFER
    
GET_CHAR:
    MOV AH, 1
    INT 21H
    MOV [SI], AL
    INC SI
    LOOP GET_CHAR
    
    MOV BYTE PTR [SI], '$'
    
    POP CX
    POP SI
    RET
GET_5_CHARS ENDP

COMPARE_STRINGS PROC
    PUSH SI
    PUSH DI
    
COMPARE_LOOP:
    MOV AL, [BX]
    MOV AH, [DI]
    CMP AL, AH
    JNE COMPARE_NOT_EQUAL
    INC BX
    INC DI
    LOOP COMPARE_LOOP
    
    POP DI
    POP SI
    CMP CX, 0
    RET
    
COMPARE_NOT_EQUAL:
    POP DI
    POP SI
    CMP CX, 1
    RET
COMPARE_STRINGS ENDP

WAIT_KEY PROC
    CALL NEW_LINE
    LEA DX, M18
    MOV AH, 9
    INT 21H
    
    MOV AH, 1
    INT 21H
    RET
WAIT_KEY ENDP

END MAIN
