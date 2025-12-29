.MODEL SMALL
.STACK 100H

.DATA
; -------- MENU --------
mMenu DB 0DH,0AH,0DH,0AH,"=== CHILDREN LEARNING SYSTEM ===",0DH,0AH
      DB "1. ABC (A-Z)",0DH,0AH
      DB "2. MATH",0DH,0AH
      DB "3. QUIZ",0DH,0AH
      DB "4. EXIT",0DH,0AH
      DB "Select Option: $"

msgAlpha DB 0DH,0AH,"Enter Alphabet (A-Z): $"   

errAlpha DB 0DH,0AH,"Error: Please enter a letter from A to Z!$"

; -------- ALPHABET STRINGS  --------
txtA DB 0DH,0AH,"A for Apple$"
txtB DB 0DH,0AH,"B for Ball$"
txtC DB 0DH,0AH,"C for Cat$"
txtD DB 0DH,0AH,"D for Dog$"
txtE DB 0DH,0AH,"E for Elephant$"
txtF DB 0DH,0AH,"F for Fish$"
txtG DB 0DH,0AH,"G for Grapes$"
txtH DB 0DH,0AH,"H for Hen$"
txtI DB 0DH,0AH,"I for Ice-Cream$"
txtJ DB 0DH,0AH,"J for Jug$"
txtK DB 0DH,0AH,"K for Kite$"
txtL DB 0DH,0AH,"L for Lion$"
txtM DB 0DH,0AH,"M for Monkey$"
txtN DB 0DH,0AH,"N for Nest$"
txtO DB 0DH,0AH,"O for Orange$"
txtP DB 0DH,0AH,"P for Parrot$"
txtQ DB 0DH,0AH,"Q for Queen$"
txtR DB 0DH,0AH,"R for Rabbit$"
txtS DB 0DH,0AH,"S for Sun$"
txtT DB 0DH,0AH,"T for Tiger$"
txtU DB 0DH,0AH,"U for Umbrella$"
txtV DB 0DH,0AH,"V for Van$"
txtW DB 0DH,0AH,"W for Watch$"
txtX DB 0DH,0AH,"X for Xylophone$"
txtY DB 0DH,0AH,"Y for Yoyo$"
txtZ DB 0DH,0AH,"Z for Zebra$"

; -------- POINTER TABLE (Vertical to Prevent Overflow) --------

table LABEL WORD
DW txtA
DW txtB
DW txtC
DW txtD
DW txtE
DW txtF
DW txtG
DW txtH
DW txtI
DW txtJ
DW txtK
DW txtL
DW txtM
DW txtN
DW txtO
DW txtP
DW txtQ
DW txtR
DW txtS
DW txtT
DW txtU
DW txtV
DW txtW
DW txtX
DW txtY
DW txtZ

; -------- MATH STRINGS --------
num1_msg DB 0DH,0AH,"Enter 1st Num (0-4): $"
num2_msg DB 0DH,0AH,"Enter 2nd Num (0-4): $"
res_msg  DB 0DH,0AH,"The Sum is: $"

; -------- QUIZ STRINGS --------
q1_msg   DB 0DH,0AH,0DH,0AH,"Q1: First letter of 'Apple'? (A/B/C): $"
q2_msg   DB 0DH,0AH,"Q2: First letter of 'Ball'? (A/B/C): $"
q3_msg   DB 0DH,0AH,"Q3: First letter of 'Cat'? (A/B/C): $"
correct  DB 0DH,0AH,"CORRECT! Proceeding...$"
wrong    DB 0DH,0AH,"WRONG! Try again from menu.$"
win_msg  DB 0DH,0AH,0DH,0AH,"CONGRATULATIONS! You passed the Quiz!$"
bye_msg  DB 0DH,0AH,"BYE BYE!$"

.CODE
MAIN PROC
    MOV AX,@DATA
    MOV DS,AX

menu:                                        
    ; Print Menu
    MOV AH,9  
    LEA DX,mMenu
    INT 21H

    ; Get User Input
    MOV AH,1
    INT 21H

    CMP AL,'1'
    JE abc_section
    CMP AL,'2'
    JE math_section
    CMP AL,'3'
    JE quiz_section
    CMP AL,'4'
    JE exit_app
    JMP menu

; =================================================
;            ABC SECTION
; =================================================
abc_section:
    MOV AH,9
    LEA DX,msgAlpha
    INT 21H   ;on Screen "Enter Alphabet" print 

    MOV AH,1
    INT 21H  ;input from user in alphabet 
    

    ; --- 1. Uppercase Logic ---
    CMP AL,'a'
    JB check_bounds
    CMP AL,'z'
    JA check_bounds
    SUB AL,32       ; Convert to uppercase

check_bounds:
    CMP AL,'A'
    JB invalid_abc
    CMP AL,'Z'
    JA invalid_abc  
    

    ; --- 2. Calculate Address Explicitly ---
    SUB AL,'A'      ; Convert 'A'->0, 'B'->1 ...
    MOV AH,0
    ADD AX,AX       ; Multiply by 2 (because DW is 2 bytes)
    
    LEA BX,table    ; Load start address of the table
    ADD BX,AX       ; Add offset (Index * 2) to BX
    
    MOV DX,[BX]     ; Move the address stored at [BX] into DX
    
    MOV AH,9        ; Print the string at DX
    INT 21H
    JMP menu

invalid_abc:
    MOV AH,9
    LEA DX,errAlpha
    INT 21H
    JMP menu

; =================================================
;               MATH SECTION
; =================================================
math_section:
    MOV AH,9
    LEA DX,num1_msg
    INT 21H 
    
    MOV AH,1
    INT 21H
    SUB AL,48
    MOV CL,AL       ; Store first num in CL

    MOV AH,9
    LEA DX,num2_msg
    INT 21H
    MOV AH,1
    INT 21H
    SUB AL,48       ; AL has second num
    
    ADD AL,CL       ; Add first num to AL
    ADD AL,48       ; Convert back to ASCII
    MOV BL,AL

    MOV AH,9
    LEA DX,res_msg
    INT 21H

    MOV DL,BL
    MOV AH,2
    INT 21H
    JMP menu

; =================================================
;               QUIZ SECTION
; =================================================
quiz_section:
    ; --- Question 1 ---
    MOV AH,9
    LEA DX,q1_msg
    INT 21H
    MOV AH,1
    INT 21H
    
    CMP AL,'A'
    JE q2
    CMP AL,'a'
    JE q2
    JMP wrong_ans

q2:
    MOV AH,9
    LEA DX,correct
    INT 21H
    
    ; --- Question 2 ---
    MOV AH,9
    LEA DX,q2_msg
    INT 21H
    MOV AH,1
    INT 21H
    
    CMP AL,'B'
    JE q3
    CMP AL,'b'
    JE q3
    JMP wrong_ans

q3:
    MOV AH,9
    LEA DX,correct
    INT 21H

    ; --- Question 3 ---
    MOV AH,9
    LEA DX,q3_msg
    INT 21H
    MOV AH,1
    INT 21H
    
    CMP AL,'C'
    JE quiz_win
    CMP AL,'c'
    JE quiz_win
    JMP wrong_ans

quiz_win:
    MOV AH,9
    LEA DX,win_msg
    INT 21H
    JMP menu

wrong_ans:
    MOV AH,9
    LEA DX,wrong
    INT 21H
    JMP menu

exit_app:
    MOV AH,9
    LEA DX,bye_msg
    INT 21H
    MOV AH,4CH
    INT 21H

MAIN ENDP
END MAIN