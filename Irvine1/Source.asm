; use QWEADZXC keys (omnidirectional) to rotate the player. use spacebar to shoot. and use your brain to code. good luck.

include Irvine32.inc
include macros.inc

.data

.data
instructions db "Welcome to the Frog Shooter Game!", 0Dh, 0Ah
             db "           ------------------------------------", 0Dh, 0Ah
             db "           Instructions:", 0Dh, 0Ah
             db "           1. You are the frog in the middle of the screen.", 0Dh, 0Ah
             db "               Use the QWEADZXC keys to shoot in 8 directions.", 0Dh, 0Ah
             db "             - Q: Shoot diagonally up-left", 0Dh, 0Ah
             db "             - W: Shoot upward", 0Dh, 0Ah
             db "             - E: Shoot diagonally up-right", 0Dh, 0Ah
             db "             - A: Shoot left", 0Dh, 0Ah
             db "             - D: Shoot right", 0Dh, 0Ah
             db "             - Z: Shoot diagonally down-left", 0Dh, 0Ah
             db "             - X: Shoot downward", 0Dh, 0Ah
             db "             - C: Shoot diagonally down-right", 0Dh, 0Ah
             db "           2. The game has 3 levels, each with unique paths and enemies.", 0Dh, 0Ah
             db "              - Each level introduces new challenges.", 0Dh, 0Ah
             db "              - You have 3 lives per level; losing all lives will restart the level.", 0Dh, 0Ah
             db "           3. The goal is to defeat all enemies and progress through the paths.", 0Dh, 0Ah
             db "              - Enemies may approach from multiple directions.", 0Dh, 0Ah
             db "           4. Press 'S' to start the game from the main menu.", 0Dh, 0Ah
             db "                         Have fun and good luck!", 0Dh, 0Ah
             db "           ------------------------------------", 0Dh, 0Ah, 0


; Error codes definitions
ERROR_FILE_NOT_FOUND    equ 2      ; File not found error code
ERROR_ACCESS_DENIED     equ 5      ; Access denied error code
ERROR_INVALID_PARAMETER equ 87     ; Invalid parameter error code

filename db "scoreboard.txt", 0     ; Hardcoded filename
PName db 100 dup(0)                 ; Buffer for player name input
fileHandle dd ?                     ; Variable to store file handle
lengthName dw ?                         ; Length of the player name input

coorX db 0
coorY db 0
complete1 db 0
complete2 db 0
complete3 db 0

rounds db 0
fire_active db 0 ; 0 = fireball not active, 1 = fireball active
start_col db 0     ; Variable to store the starting column (initially set to 0)
start_row db 0     ; Variable to store the starting row (initially set to 0)
counter db 0
paused db 0

initX db 13
initY db 5 
 gameC byte 0

string_row db 5    ; Row where the string starts (initially 10)
string_col db 25

  mainSrc BYTE "|++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|", 0
          BYTE "|                                                                                                |", 0
          BYTE "|                                                                                                |", 0
          BYTE "|                                                                                                |", 0
          BYTE "|                                                                                                |", 0
          BYTE "|                                                                                                |", 0
          BYTE "|                                                                                                |", 0
          BYTE "|                                                                                                |", 0
          BYTE "|                      ~~~~~~~~ ~~     ~~ ~~     ~~ ~~~~~~~~     ~~~                             |", 0
          BYTE "|                           ~~  ~~     ~~ ~~~   ~~~ ~~     ~~   ~~ ~~                            |", 0
          BYTE "|                          ~~   ~~     ~~ ~~~~ ~~~~ ~~     ~~  ~~   ~~                           |", 0
          BYTE "|                         ~~    ~~     ~~ ~~ ~~~ ~~ ~~~~~~~~  ~~     ~~                          |", 0
          BYTE "|                        ~~     ~~     ~~ ~~     ~~ ~~     ~~ ~~~~~~~~~                          |", 0
          BYTE "|                       ~~      ~~     ~~ ~~     ~~ ~~     ~~ ~~     ~~                          |", 0
          BYTE "|                      ~~~~~~~~  ~~~~~~~  ~~     ~~ ~~~~~~~~  ~~     ~~                          |", 0
          BYTE "|                                                                                                |", 0
          BYTE "|                                                                                                |", 0
          BYTE "|                                                                                                |", 0
          BYTE "|                                                                                                |", 0
          BYTE "|                                                                                                |", 0
          BYTE "|                                                                                                |", 0
          BYTE "|                                                                                                |", 0
          BYTE "|                                                                                                |", 0
          BYTE "|                                                                                                |", 0
          BYTE "|++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|", 0


   walls BYTE "___________________________________________________________________________________________________ ", 0
          BYTE "|                                                                                                  |", 0
          BYTE "|                                                                                                  |", 0
          BYTE "|                                                                                                  |", 0
          BYTE "|                                                                                                  |", 0
          BYTE "|                                                                                                  |", 0
          BYTE "|                                                                                                  |", 0
          BYTE "|                                                                                                  |", 0
          BYTE "|                                                                                                  |", 0
          BYTE "|                                                                                                  |", 0
          BYTE "|                                                                                                  |", 0
          BYTE "|                                                                                                  |", 0
          BYTE "|                                                                                                  |", 0
          BYTE "|                                                                                                  |", 0
          BYTE "|                                                                                                  |", 0
          BYTE "|                                                                                                  |", 0
          BYTE "|                                                                                                  |", 0
          BYTE "|                                                                                                  |", 0
          BYTE "|                                                                                                  |", 0
          BYTE "|                                                                                                  |", 0
          BYTE "|                                                                                                  |", 0
          BYTE "|                                                                                                  |", 0
          BYTE "|                                                                                                  |", 0
          BYTE "|                                                                                                  |", 0
          BYTE "|__________________________________________________________________________________________________|", 0


  level2x BYTE " __________________________________________________________________________________________________ ", 0
          BYTE "|             ________________________________________________________________________             |", 0
          BYTE "|            /                                                                        \            |", 0
          BYTE "|           /                                                                          \           |", 0
          BYTE "|          /                                                                            \          |", 0
          BYTE "|         /                                                                              \         |", 0
          BYTE "|        /                                                                                \        |", 0
          BYTE "|       /                                                                                  \       |", 0
          BYTE "|      /                                                                                    \      |", 0
          BYTE "|     /                                                                                      \     |", 0
          BYTE "|    /                                                                                        \    |", 0
          BYTE "|   /                                                                                          \   |", 0
          BYTE "|  /                                                                                            \  |", 0
          BYTE "|  \                                                                                            /  |", 0
          BYTE "|   \                                                                                          /   |", 0
          BYTE "|    \                                                                                        /    |", 0
          BYTE "|     \                                                                                      /     |", 0
          BYTE "|      \                                                                                    /      |", 0
          BYTE "|       \                                                                                  /       |", 0
          BYTE "|        \                                                                                /        |", 0
          BYTE "|         \                                                                              /         |", 0
          BYTE "|          \                                                                            /          |", 0
          BYTE "|           \                                                                          /           |", 0
          BYTE "|            \________________________________________________________________________/            |", 0
          BYTE "|__________________________________________________________________________________________________|", 0

 level2Walls BYTE " __________________________________________________________________________________________________ ", 0
             BYTE "                                                  /\                                                ", 0
             BYTE "                                                 /  \                                               ", 0
             BYTE "                                                /    \                                              ", 0
             BYTE "                                               /      \                                             ", 0
             BYTE "                                              /        \                                            ", 0
             BYTE "                                             /          \                                           ", 0
             BYTE "                                            /            \                                          ", 0
             BYTE "                                           /              \                                         ", 0
             BYTE "                                          /                \                                        ", 0
             BYTE "                                         /                  \                                       ", 0
             BYTE "                                        /                    \                                      ", 0
             BYTE "                                       /                      \                                     ", 0
             BYTE "                                      /                        \                                    ", 0
             BYTE "                                     /                          \                                   ", 0
             BYTE "                                    /                            \                                  ", 0
             BYTE "                                   /                              \                                 ", 0
             BYTE "                                  /                                \                                ", 0
             BYTE "                                 /                                  \                               ", 0
             BYTE "                                /                                    \                              ", 0
             BYTE "                               /                                      \                             ", 0
             BYTE "                              /                                        \                            ", 0
             BYTE "                             /                                          \                           ", 0
             BYTE "                            /____________________________________________\                          ", 0
             BYTE "____________________________________________________________________________________________________", 0



 level3Walls BYTE " __________________________________________________________________________________________________ ", 0
             BYTE "                                                 /  \                                               ", 0
             BYTE "                                                /    \                                              ", 0
             BYTE "                                               /      \                                             ", 0
             BYTE "                                              /        \                                            ", 0
             BYTE "                                             /          \                                           ", 0
             BYTE "                                            /            \                                          ", 0
             BYTE "                                           /              \                                         ", 0
             BYTE "                                          /                \                                        ", 0
             BYTE "                                         /                  \                                       ", 0
             BYTE "                                        /                    \                                      ", 0
             BYTE "                                       /                      \                                     ", 0
             BYTE "                                       \                      /                                     ", 0
             BYTE "                                        \                    /                                      ", 0
             BYTE "                                         \                  /                                       ", 0
             BYTE "                                          \                /                                        ", 0
             BYTE "                                           \              /                                         ", 0
             BYTE "                                            \            /                                          ", 0
             BYTE "                                             \          /                                           ", 0
             BYTE "                                              \        /                                            ", 0
             BYTE "                                               \      /                                             ", 0
             BYTE "                                                \    /                                              ", 0
             BYTE "                                                 \  /                                               ", 0
             BYTE "                                                  \/                                                ", 0
             BYTE "____________________________________________________________________________________________________", 0



    ; Player sprite
    player_right BYTE "  ()-()  ", 0
                 BYTE ",-(___)-, ", 0
                 BYTE " _> O >_ ", 0
                 BYTE "  \/ \/  ", 0
                 BYTE " ^-^ ^-^ ", 0

     player_left BYTE "  ()-()  ", 0
                 BYTE ",-(___)-, ", 0
                 BYTE " _< O <_ ", 0
                 BYTE "  \/ \/  ", 0
                 BYTE " ^-^ ^-^ ", 0

       player_up BYTE "  ()-()  ", 0
                 BYTE ",-(___)-, ", 0
                 BYTE " _^ O ^_ " , 0
                 BYTE "  \/ \/  ", 0
                 BYTE " ^-^ ^-^ ", 0

    player_down BYTE " ^-^ ^-^ ", 0
                BYTE "  /\ /\  ", 0
                BYTE " _^ O ^_ ", 0
                BYTE ",-(---)-, ", 0
                BYTE "  ()-()  ", 0

    player_upright BYTE "  ()-()  ", 0
                 BYTE ",-(___)-, ", 0
                 BYTE " _^ O ^_ ", 0
                 BYTE "  \/ \/  ", 0
                 BYTE " ^-^ ^-^ ", 0

    player_upleft BYTE "  ()-()  ", 0
                 BYTE ",-(___)-, ", 0
                 BYTE " _^ O ^_ ", 0
                 BYTE "  \/ \/  ", 0
                 BYTE " ^-^ ^-^ ", 0

    player_downright  BYTE " ^-^ ^-^ ", 0
                BYTE "  /\ /\  ", 0
                BYTE " _^ O ^_ ", 0
                BYTE ",-(---)-, ", 0
                BYTE "  ()-()  ", 0

    player_downleft  BYTE " ^-^ ^-^ ", 0
                BYTE "  /\ /\  ", 0
                BYTE " _^ O ^_ ", 0
                BYTE ",-(---)-, ", 0
                BYTE "  ()-()  " , 0

    ; Player's starting position (center)
    xPos db 57     ; Column (X)
    yPos db 13      ; Row (Y)

    xDir db 0
    yDir db 0

    ; Default character (initial direction)
    inputChar db 0
    direction db "d"

    ; Colors for the emitter and player
    color_red db 4       ; Red
    color_green db 2     ; Green
    color_yellow db 14   ; Yellow (for fire symbol)

    current_color db 4   ; Default player color (red)

    emitter_color1 db 2  ; Green
    emitter_color2 db 4  ; Red

    fire_color db 14     ; Fire symbol color (Yellow)

    ; Emitter properties
    emitter_symbol db "#"
    emitter_row db 0    ; Two rows above player (fixed row for emitter)
    emitter_col db 1    ; Starting column of the emitter

    ; Fire symbol properties (fired from player)
    fire_symbol db "(", 0
    fire_row db 0        ; Fire will be fired from the player's position
    fire_col db 0        ; Initial fire column will be set in the update logic

    ; Interface variables
    score db 0          ; Player's score
    lives db 3          ; Player's lives
    levelInfo db 1
    
    ; Counter variables for loops
    counter1 db 0
    counter2 db 0

    path byte "0",0
.code

FireBall PROC
    ; Fire a projectile from the player's current face direction

    mov dl, xPos      ; Fire column starts at the player's X position
    mov dh, yPos      ; Fire row starts at the player's Y position

    mov fire_col, dl  ; Save the fire column position
    mov fire_row, dh  ; Save the fire row position

    mov al, direction
    cmp al, "w"
    je fire_up

    cmp al, "x"
    je fire_down

    cmp al, "a"
    je fire_left

    cmp al, "d"
    je fire_right

    cmp al, "q"
    je fire_upleft

    cmp al, "e"
    je fire_upright

    cmp al, "z"
    je fire_downleft

    cmp al, "c"
    je fire_downright

    jmp end_fire

fire_up:
    mov fire_row, 14         ; Move fire position upwards
    mov fire_col, 59         ; Center fire position
    mov xDir, 0
    mov yDir, -1
    jmp fire_loop

fire_down:
    mov fire_row, 18         ; Move fire position downwards
    mov fire_col, 59         ; Center fire position
    mov xDir, 0
    mov yDir, 1
    jmp fire_loop

fire_left:
    mov fire_col, 55         ; Move fire position leftwards
    mov fire_row, 15        ; Center fire position
    mov xDir, -1
    mov yDir, 0
    jmp fire_loop

fire_right:
    mov fire_col, 62         ; Move fire position rightwards
    mov fire_row, 15         ; Center fire position
    mov xDir, 1
    mov yDir, 0
    jmp fire_loop

fire_upleft:
    mov fire_row, 14         ; Move fire position upwards
    mov fire_col, 58        ; Move fire position leftwards
    mov xDir, -1
    mov yDir, -1
    jmp fire_loop

fire_upright:
    mov fire_row, 14         ; Move fire position upwards
    mov fire_col, 59         ; Move fire position rightwards
    mov xDir, 1
    mov yDir, -1
    jmp fire_loop

fire_downleft:
    mov fire_row, 18         ; Move fire position downwards
    mov fire_col, 55         ; Move fire position leftwards
    mov xDir, -1
    mov yDir, 1
    jmp fire_loop

fire_downright:
    mov fire_row, 18         ; Move fire position downwards
    mov fire_col, 59         ; Move fire position rightwards
    mov xDir, 1
    mov yDir, 1
    jmp fire_loop

fire_loop:
    ; Initialise fire position
    mov dl, fire_col
    mov dh, fire_row
    call GoToXY

    ; Loop to move the fireball in the current direction
    L1:

        ; Ensure fire stays within the bounds of the emitter wall
        cmp dl, 11           ; Left wall boundary
        jle end_fire

        cmp dl, 106            ; Right wall boundary
        jge end_fire

        cmp dh, 5             ; Upper wall boundary
        jle end_fire

        cmp dh, 27            ; Lower wall boundary
        jge end_fire

        ; Print the fire symbol at the current position
        movzx eax, fire_color    ; Set fire color
        call SetTextColor

        add dl, xDir
        add dh, yDir
        call Gotoxy

        mWrite "("

        ; Continue moving fire in the current direction (recursive)
        mov eax, 5
        call Delay

        ; erase the fire before redrawing it
        call GoToXY
        mWrite " "

        jmp L1

    end_fire:
        mov dx, 0
        call GoToXY

    ret
FireBall ENDP

InstructionsScreen PROC
    ; Clear the screen and display instructions
    call clrscr             ; Clears the screen
mov dl, 20
mov dh, 5
call Gotoxy
    mov edx, OFFSET instructions   ; Load the address of the instructions string
    call WriteString                    ; Display the instructions

wait_for_start:
    call ReadKey                   ; Wait for a key press
    cmp al, 's'                    ; Check if the key is 'S'
    je start_game                  ; If 'S', jump to start_game
    jmp wait_for_start             ; Otherwise, wait again

start_game:
    ret                            ; Return to caller (start game)
InstructionsScreen ENDP


;==========================================================================

Options PROC

    mov dl,20
	mov dh,21
	call Gotoxy
	mWrite <"1. Start Game",0ah,0dh>
	inc dh
	call Gotoxy
	mWrite <"2. Instructions",0ah,0dh>
	inc dh
	call Gotoxy
	mWrite <"3. High Scores",0ah,0dh>
	inc dh
	call Gotoxy
	mWrite <"4. Exit",0ah,0dh>

	mov eax, Green + (black * 16)
	call SetTextColor

	inc dh
	call Gotoxy
	mWrite "Choice : "
    jmp takeInput 

    takeInput:
	call ReadInt
	mov gameC, al

cmp gameC, 1
je start

cmp gameC, 2
je inst

cmp gameC, 3
je scoreSrc

cmp gameC, 4
je endlabel
jne takeInput

start:
; Initialize screen and emitter
    call InitialiseScreen

    ;call FUN
call MovePlayer
    ; Call Player Cannon movement function(this function is recursive, and will repeat until the game is either won or lost)

inst:
call InstructionsScreen
jmp start

scoreSrc :
;call HighScores
jmp endlabel

endlabel :

ret
Options ENDP

;--------------------------------------------------------------------------
FUN PROC

    ; Initialize variables
    mov esi, offset path        ; Pointer to the string path
    mov dl, 14                  ; Starting column (left edge)
    mov dh, 6                   ; Starting row (top edge)

    ; Store the starting position
    mov start_col, dl
    mov start_row, dh

    ; Print the top edge
top_edge:
    mov al, [esi]               ; Get the current character from the path string
    cmp al, 0                   ; Check for null terminator
    je done                     ; Exit if string ends
    call Gotoxy                 ; Set cursor position to (dl, dh)
    call WriteChar              ; Print the character
    mov eax, 50                 ; Delay
    call Delay

;mov coorY, dh
;mov coorX, dl
 ;call MovePlayer

;mov dh, coorY
;mov dl, coorX

    inc dl                      ; Move right
    cmp dl, 107                 ; Stop at the right boundary
    jl top_edge                 ; Continue along the top edge

    ; Print the right edge
    dec dl                      ; Adjust `dl` for starting the next edge
right_edge:
    mov al, [esi]
    cmp al, 0
    je done
    call Gotoxy
    call WriteChar

;mov coorY, dh
;mov coorX, dl
; call MovePlayer

;mov dh, coorY
;mov dl, coorX

    mov eax, 200
    call Delay
    inc dh                      ; Move down
    cmp dh, 28                  ; Stop at the bottom boundary
    jl right_edge

    ; Print the bottom edge
    dec dh                      ; Adjust `dh` for starting the next edge
bottom_edge:
    mov al, [esi]
    cmp al, 0
    je done
    call Gotoxy
    call WriteChar

;mov coorY, dh
;mov coorX, dl
; call MovePlayer

;mov dh, coorY
;mov dl, coorX

    mov eax, 50
    call Delay
    dec dl                      ; Move left
    cmp dl, 13                  ; Stop at the left boundary (10 + 1)
    jg bottom_edge

    ; Print the left edge
    inc dl                      ; Adjust `dl` for starting the next edge
left_edge:
    mov al, [esi]
    cmp al, 0
    je done
    call Gotoxy
    call WriteChar

;mov coorY, dh
;mov coorX, dl
 ;call MovePlayer

;mov dh, coorY
;mov dl, coorX

    mov eax, 200
    call Delay
    dec dh                      ; Move up
    cmp dh, 10   
    je level2 ; Stop at the top boundary (4 + 1)
    jg left_edge

level2:
call clrscr
call InitialiseScreen2

mov esi, offset path  ; Pointer to the string path
mov dl, 61                   ; Starting column (center-top position)
mov dh, 6                    ; Starting row (top edge)
call Gotoxy
mov al, [esi]
call WriteChar

;mov coorY, dh
;mov coorX, dl
 ;call MovePlayer

;mov dh, coorY
;mov dl, coorX


; Store the starting position
mov start_col, dl
mov start_row, dh

; Print the top of the triangle
top_edge2:
    mov al, [esi]            ; Get the current character from the path string
    cmp al, 0                ; Check if we reached the end of the string
    je done                  ; Exit if string ends

    call Gotoxy              ; Set cursor position to (dl, dh)
    call WriteChar           ; Print the character

;mov coorY, dh
;mov coorX, dl
 ;call MovePlayer

;mov dh, coorY
;mov dl, coorX


    mov eax, 100              ; Delay
    call Delay               ; Create delay

    add dl, 1                ; Move to the right (increment column)
    add dh, 1                ; Move down (increment row)

    cmp dl, 97               ; Check if dl exceeds the right boundary (73)
    jg continuexy                  ; Exit if we have reached the boundary

    cmp dh, 26               ; Check if dh exceeds the bottom boundary (27)
    jg continuexy                  ; Exit if we have reached the boundary

    jmp top_edge2            ; Continue printing the diagonal line

continuexy:
    mov dh, 26               ; Set the row to 27
    mov dl, 80               ; Set the starting column to 73

second_row:
    mov al, [esi]            ; Get the current character from the path string
    cmp al, 0                ; Check if we reached the end of the string
    je continuexyz                  ; Exit if string ends

    call Gotoxy              ; Set cursor position to (dl, dh)
    call WriteChar           ; Print the character

;mov coorY, dh
;mov coorX, dl
 ;call MovePlayer

;mov dh, coorY
;mov dl, coorX

    mov eax, 100              ; Delay
    call Delay               ; Delay for 50ms

    sub dl, 1                ; Move left (decrement dl)
    
    cmp dl, 40               ; Check if we reached the left boundary (dl = 29)
    jge second_row           ; If dl is greater or equal to 29, continue printing

continuexyz:
    mov dl, 40               ; Set the starting column to 29
    mov dh, 26               ; Set the starting row to 27

top_edge3:
    mov al, [esi]            ; Get the current character from the path string
    cmp al, 0                ; Check if we reached the end of the string
    je done                  ; Exit if string ends

    call Gotoxy              ; Set cursor position to (dl, dh)
    call WriteChar           ; Print the character

;mov coorY, dh
;mov coorX, dl
 ;call MovePlayer

;mov dh, coorY
;mov dl, coorX

    mov eax, 100              ; Delay
    call Delay               ; Delay for 50ms

    add dl, 1                ; Move right (increment dl)
    sub dh, 1                ; Move up (decrement dh)

    cmp dl, 61               ; Check if we reached the right boundary (dl = 54)
    jg level3x                  ; Exit if dl is greater than 54

    cmp dh, 7                ; Check if we reached the top boundary (dh = 6)
    jl level3x                  ; Exit if dh is less than 6

    jmp top_edge3            ; Continue the loop if neither boundary is reached


;============================================================= LEVEL 3 =========================================================
level3x:
;call clrscr
call InitialiseScreen3

mov esi, offset path         ; Pointer to the string path
mov dl, 61                    ; Starting column (54)
mov dh, 5                     ; Starting row (6)
call Gotoxy                  ; Set cursor to starting position

; Store the starting position
mov start_col, dl
mov start_row, dh

; Print the diagonal path
top_edged2:
    mov al, [esi]            ; Get the current character from the path string
    cmp al, 0                ; Check if we reached the end of the string
    je done                  ; Exit if string ends

    call Gotoxy              ; Set cursor position to (dl, dh)
    call WriteChar           ; Print the character

;mov coorY, dh
;mov coorX, dl
 ;call MovePlayer

;mov dh, coorY
;mov dl, coorX

    mov eax, 100             ; Delay for 100ms (adjust as necessary)
    call Delay               ; Create delay

    add dl, 1                ; Move to the right (increment column)
    add dh, 1                ; Move down (increment row)

    cmp dl, 73               ; Check if we reached the right boundary (73)
    jg continuexyd                  ; Exit if dl is greater than 73

    cmp dh, 15               ; Check if we reached the bottom boundary (13)
    jg continuexyd                  ; Exit if dh is greater than 13

    jmp top_edged2           ; Continue printing the diagonal line


continuexyd:
    mov dh, 16               ; Set the starting row to 14
    mov dl, 71               ; Set the starting column to 72

top_edge4:
    mov al, [esi]            ; Get the current character from the path string
    cmp al, 0                ; Check if we reached the end of the string
    je continuexyzd           ; Exit if string ends

    call Gotoxy              ; Set cursor position to (dl, dh)
    call WriteChar           ; Print the character

;mov coorY, dh
;mov coorX, dl
 ;call MovePlayer

;mov dh, coorY
;mov dl, coorX

    mov eax, 100             ; Delay for 100ms (adjust as necessary)
    call Delay               ; Create delay

    sub dl, 1                ; Move to the left (decrement column)
    add dh, 1                ; Move down (increment row)

    cmp dl, 56               ; Check if we reached the left boundary (54)
    jl continuexyzd          ; Exit if dl is less than 54

    cmp dh, 26               ; Check if we reached the bottom boundary (26)
    jg continuexyzd           ; Exit if dh is greater than 26

    jmp top_edge4            ; Continue printing the diagonal line

continuexyzd:
    mov dl, 60               ; Set the starting column to 61
    mov dh, 26               ; Set the starting row to 27

top_edged3:
    mov al, [esi]            ; Get the current character from the path string
    cmp al, 0                ; Check if we reached the end of the string
    je continuewd            ; Exit if string ends

    call Gotoxy              ; Set cursor position to (dl, dh)
    call WriteChar           ; Print the character

;mov coorY, dh
;mov coorX, dl
 ;call MovePlayer

;mov dh, coorY
;mov dl, coorX

    mov eax, 100             ; Delay for 100ms (adjust as necessary)
    call Delay               ; Delay for 100ms

    sub dl, 1                ; Move left (decrement dl)
    sub dh, 1                ; Move up (decrement dh)

    cmp dl, 47               ; Check if we reached the left boundary (dl = 48)
    jl continuewd            ; Exit if dl is less than 48

    cmp dh, 17               ; Check if we reached the top boundary (dh = 17)
    jl continuewd            ; Exit if dh is less than 17

    jmp top_edged3           ; Continue printing the diagonal line

continuewd:
    mov dl, 50                ; Starting position for dl
    mov dh, 15                ; Starting position for dh

top_edged3d:
    mov al, [esi]             ; Get the current character from the path string
    cmp al, 0                 ; Check if we reached the end of the string
    je done                   ; Exit if string ends

    call Gotoxy               ; Set cursor position to (dl, dh)
    call WriteChar            ; Print the character

;mov coorY, dh
;mov coorX, dl
 ;call MovePlayer

;mov dh, coorY
;mov dl, coorX

    mov eax, 100              ; Delay
    call Delay                ; Delay for 50ms

    add dl, 1                 ; Move right (increment dl)
    sub dh, 1                 ; Move up (decrement dh)

    cmp dl, 60                ; Check if dl exceeds 60
    jg done                   ; Exit if dl is greater than 60

    cmp dh, 6                 ; Check if dh is less than 6
    jl done                   ; Exit if dh is less than 6

    jmp top_edged3d           ; Continue the loop if neither boundary is reached

done:
    add complete3, 1          ; Mark completion
    cmp complete3, 1          ; Check if it's completed
    je exitLabel              ; If done, jump to exit

exitLabel:

mov dh, 30
mov dl, 0
call Gotoxy

    ret                       ; Exit the procedure
FUN ENDP

;-------------------------------------------------------------------------

comment @

writeToFile1 PROC
    ; Open or create the file
    mov edx, OFFSET filename        ; Load the filename address
    mov ecx, OPEN_ALWAYS            ; Open mode: create if not exists, open if exists
    call CreateFile                 ; Open or create the file

    ; Check if the file was created or opened successfully
    cmp eax, INVALID_HANDLE_VALUE   ; Check if the handle is invalid
    je show_error_message           ; Jump to error handler if invalid

    mov fileHandle, eax             ; Store the file handle

    ; Move file pointer to the end of the file for appending
    mov eax, fileHandle             ; Load file handle into EAX
    mov edx, 0                      ; Offset: 0 (move to end of file)
    mov ecx, FILE_END               ; Seek mode: end of file
    call SetFilePointer             ; Move file pointer
    cmp eax, INVALID_HANDLE_VALUE   ; Check for errors
    je show_error_message           ; Jump to error handler if failed

    ; Input the player's name from the specified coordinates
    mov dl, 20                      ; X-coordinate
    mov dh, 25                      ; Y-coordinate
    call GetPlayerName              ; Custom procedure to input player name

    ; Add a newline after the player name
    mov eax, OFFSET PName           ; Address of player name buffer
    movzx ecx, lengthName              ; Length of the name
    mov byte ptr [eax + ecx], 13    ; Add carriage return (newline)
    mov byte ptr [eax + ecx + 1], 10 ; Add line feed
    mov byte ptr [eax + ecx + 2], 0 ; Null-terminate for safety

    ; Write the player's name to the file
    mov edx, OFFSET PName           ; Address of player name
    movzx ecx, lengthName                 ; Length of player name + newline
    add ecx, 2                      ; Include newline characters
    call WriteFile                  ; Write to the file

    ; Check for writing errors
    jc show_error_message           ; Jump to error handler if failed

    ; Close the file
    mov eax, fileHandle             ; Load file handle into EAX
    call CloseFile                  ; Close the file handle

    ret

show_error_message:
    ; Handle file creation or write failure
    mWrite "Error handling file operation!"  ; Display error message
    ret

writeToFile1 ENDP

; Helper procedure: Input player name from coordinates
GetPlayerName PROC
    pushad                          ; Save registers

    ; Move to specified coordinates and input the player name
    mov dl, 40                      ; X-coordinate
    mov dh, 25                      ; Y-coordinate
    call GotoXY                     ; Move cursor to specified location
    mov edx, OFFSET PName           ; Address to store player name
    mov ecx, 100                    ; Maximum length of the name
    call ReadString                 ; Custom procedure to read string input

    ; Calculate string length
    call StringLength               ; Calculate the length of the input string
    mov lengthName, ax                  ; Store length in `length` variable

    popad                           ; Restore registers
    ret
GetPlayerName ENDP


; Procedure to calculate the length of a null-terminated string
StringLength PROC
    pushad                          ; Save registers
    mov esi, edx                    ; Address of the string
    xor ecx, ecx                    ; Clear ECX (will count characters)

find_null:
    mov al, byte ptr [esi + ecx]    ; Load a byte from the string
    cmp al, 0                       ; Check if it is null terminator
    je done                         ; If null terminator, we're done
    inc ecx                         ; Increment the counter
    jmp find_null                   ; Repeat for the next character

done:
    mov ax, cx                      ; Copy the count to AX
    popad                           ; Restore registers
    ret
StringLength ENDP

@
;--------------------------------------------------------------------------
DrawMenu PROC
	call clrscr

    mov dl,40
	mov dh,2
	call Gotoxy
	mWrite <"Merey Shaistah project mein Khush Aamdeed  ">
	mov eax, Green + (black * 16)
	call SetTextColor
	

    mov eax, white + (black * 16)
	call SetTextColor

	mov dl, 10
	mov dh, 4
	call Gotoxy

	mov esi, offset mainSrc

	mov counter1, 50
	mov counter2, 99
	movzx ecx, counter1
	printcolumn:
		mov counter1, cl
		movzx ecx, counter2
		printrow:
			mov eax, [esi]
			call WriteChar
            
			inc esi
		loop printrow
		
        dec counter1
		movzx ecx, counter1

		mov dl, 10
		inc dh
		call Gotoxy
	loop printcolumn

    ;-----------------------------------------------------
 mov dh,20
mov dl, 20
    call GoToXY

    mWrite "Enter Player Name : "
    mov edx, offset PName
    mov ecx, 80
    call ReadString

    cmp ecx, 80
    jne continue

    continue : 
;    call writeToFile1

    call Options


	ret
DrawMenu ENDP
;---------------------------------------------------------------------------

;----------------------------------------------------------------------------

DrawWall PROC
	call clrscr

    mov dl,19
	mov dh,2
	call Gotoxy
	mWrite <"SCORE = ">
	mov eax, Green + (black * 16)
	call SetTextColor
	mov al, score
	call WriteDec

    mov eax, Red + (black * 16)
	call SetTextColor

	mov dl,90
	mov dh,2
	call Gotoxy
	mWrite <"LIVES = ">
	mov eax, Red + (black * 16)
	call SetTextColor
	mov al, lives
	call WriteDec

	mov eax, Blue + (black * 16)
	call SetTextColor

	mov dl,52
	mov dh,2
	call Gotoxy

	mWrite "LEVEL NUMBER " 
	mov al, levelInfo
	call WriteDec

	mov eax, Yellow + (black*16)
	call SetTextColor
    
    mov dl,3
	mov dh,10
	call Gotoxy
	mWrite <0ah,0dh,"   Nahi">

    mov dl,3
	mov dh,13
	call Gotoxy
    mWrite <0ah,0dh,"   hogi",0ah,0dh>

    mov dl,3
	mov dh,16
	call Gotoxy
    mWrite <0ah,0dh,"   coal",0ah,0dh>

    mov dl,3
	mov dh,19
	call Gotoxy
    mWrite <0ah,0dh,"   pass",0ah,0dh>

    mov eax, Red + (black * 16)
	call SetTextColor

	mov dl, 10
	mov dh, 4
	call Gotoxy



	mov esi, offset walls

	mov counter1, 50
	mov counter2, 101
	movzx ecx, counter1
	printcolumn:
		mov counter1, cl
		movzx ecx, counter2
		printrow:
			mov eax, [esi]
			call WriteChar
            
			inc esi
		loop printrow
		
        dec counter1
		movzx ecx, counter1

		mov dl, 10
		inc dh
		call Gotoxy
	loop printcolumn



	ret
DrawWall ENDP
;---------------------------------------------------------------------

DrawWall2 PROC
	call clrscr

    mov dl,19
	mov dh,2
	call Gotoxy
	mWrite <"SCORE = ">
	mov eax, Green + (black * 16)
	call SetTextColor
mov score, 0
	mov al, score
	call WriteDec

    mov eax, Red + (black * 16)
	call SetTextColor

	mov dl,90
	mov dh,2
	call Gotoxy
	mWrite <"LIVES = ">
	mov eax, Red + (black * 16)
	call SetTextColor
mov lives, 3
	mov al, lives
	call WriteDec

	mov eax, Blue + (black * 16)
	call SetTextColor

	mov dl,52
	mov dh,2
	call Gotoxy

	mWrite "LEVEL NUMBER " 
	mov al, 2
	call WriteDec

	mov eax, Yellow + (black*16)
	call SetTextColor
    
    mov dl,3
	mov dh,10
	call Gotoxy
	mWrite <0ah,0dh,"   Nahi">

    mov dl,3
	mov dh,13
	call Gotoxy
    mWrite <0ah,0dh,"   hogi",0ah,0dh>

    mov dl,3
	mov dh,16
	call Gotoxy
    mWrite <0ah,0dh,"   coal",0ah,0dh>

    mov dl,3
	mov dh,19
	call Gotoxy
    mWrite <0ah,0dh,"   pass",0ah,0dh>

    mov eax, Red + (black * 16)
	call SetTextColor

	mov dl, 10
	mov dh, 4
	call Gotoxy



	mov esi, offset level2Walls

	mov counter1, 50
	mov counter2, 101
	movzx ecx, counter1
	printcolumn:
		mov counter1, cl
		movzx ecx, counter2
		printrow:
			mov eax, [esi]
			call WriteChar
            
			inc esi
		loop printrow
		
        dec counter1
		movzx ecx, counter1

		mov dl, 10
		inc dh
		call Gotoxy
	loop printcolumn



	ret
DrawWall2 ENDP
;---------------------------------------------------------------------


DrawWall3 PROC
	call clrscr

    mov dl,19
	mov dh,2
	call Gotoxy
	mWrite <"SCORE = ">
	mov eax, Green + (black * 16)
	call SetTextColor
    mov score, 0
	mov al, score
	call WriteDec

    mov eax, Red + (black * 16)
	call SetTextColor

	mov dl,90
	mov dh,2
	call Gotoxy
	mWrite <"LIVES = ">
	mov eax, Red + (black * 16)
	call SetTextColor
mov lives, 3
	mov al, lives
	call WriteDec

	mov eax, Blue + (black * 16)
	call SetTextColor

	mov dl,52
	mov dh,2
	call Gotoxy

	mWrite "LEVEL NUMBER " 
	mov al, 3
	call WriteDec

	mov eax, Yellow + (black*16)
	call SetTextColor
    
    mov dl,3
	mov dh,10
	call Gotoxy
	mWrite <0ah,0dh,"   Nahi">

    mov dl,3
	mov dh,13
	call Gotoxy
    mWrite <0ah,0dh,"   hogi",0ah,0dh>

    mov dl,3
	mov dh,16
	call Gotoxy
    mWrite <0ah,0dh,"   coal",0ah,0dh>

    mov dl,3
	mov dh,19
	call Gotoxy
    mWrite <0ah,0dh,"   pass",0ah,0dh>

    mov eax, Red + (black * 16)
	call SetTextColor

	mov dl, 10
	mov dh, 4
	call Gotoxy



	mov esi, offset level3Walls

	mov counter1, 50
	mov counter2, 101
	movzx ecx, counter1
	printcolumn:
		mov counter1, cl
		movzx ecx, counter2
		printrow:
			mov eax, [esi]
			call WriteChar
            
			inc esi
		loop printrow
		
        dec counter1
		movzx ecx, counter1

		mov dl, 10
		inc dh
		call Gotoxy
	loop printcolumn



	ret
DrawWall3 ENDP

;-----------------------------------------------------------------------
PrintPlayer PROC
    mov eax, green + (black * 16)
    call SetTextColor

    mov al, direction
    cmp al, "w"
    je print_up

    cmp al, "x"
    je print_down

    cmp al, "a"
    je print_left

    cmp al, "d"
    je print_right

    cmp al, "q"
    je print_upleft

    cmp al, "e"
    je print_upright

    cmp al, "z"
    je print_downleft

    cmp al, "c"
    je print_downright

    ret

    print_up:
        mov esi, offset player_up
        jmp print

    print_down:
        mov esi, offset player_down
        jmp print

    print_left:
        mov esi, offset player_left
        jmp print

    print_right:
        mov esi, offset player_right
        jmp print

    print_upleft:
        mov esi, offset player_upleft
        jmp print

    print_upright:
        mov esi, offset player_upright
        jmp print

    print_downleft:
        mov esi, offset player_downleft
        jmp print

    print_downright:
        mov esi, offset player_downright
        jmp print

    print:
    mov dl, xPos
    mov dh, yPos
    call GoToXY

    mov counter1, 5
	mov counter2, 10
	movzx ecx, counter1
	printcolumn:
		mov counter1, cl
		movzx ecx, counter2
		printrow:
			mov eax, [esi]
			call WriteChar

        jmp continue1
           
        continue1:
			inc esi
		loop printrow

		movzx ecx, counter1

		mov dl, xPos
		inc dh
		call Gotoxy
	loop printcolumn
    
ret
PrintPlayer ENDP

MovePlayer PROC
    ; Check if game is paused and handle the display of pause message
    mov dx, 0
    call GoToXY
checkInput:
    ; Delay for smoother input processing
    mov eax, 5
    call Delay

    ; If the game is paused, skip calling FUN and continue input checking
    cmp paused, 1
    je skipFUN

    ; Call FUN to print string if the game is not paused

skipFUN:
    ; Read key input
    mov eax, 0
    call ReadKey
    mov inputChar, al

    ; Check for pause toggle key ('p')
    cmp inputChar, "p"
    je toggle_pause

    ; Check if game is paused, and if so, skip further actions
    cmp paused, 1
    je checkInput

    ; Check for shooting action (Spacebar)
    cmp inputChar, VK_SPACE
    je shoot

    ; Check for movement keys and update direction
    cmp inputChar, "w"
    je move
    cmp inputChar, "a"
    je move
    cmp inputChar, "x"
    je move
    cmp inputChar, "d"
    je move
    cmp inputChar, "q"
    je move
    cmp inputChar, "e"
    je move
    cmp inputChar, "z"
    je move
    cmp inputChar, "c"
    je move
    jmp checkInput

move:
    ; Update player direction based on input
    mov al, inputChar
    mov direction, al
    jmp chosen

toggle_pause:
    ; Toggle the pause state (0 = unpaused, 1 = paused)
    mov al, paused
    xor al, 1           ; Toggle between 0 and 1
    mov paused, al

    ; Display pause message if game is paused
    cmp paused, 1
    jne unpause
    mov dh, 30
    mov dl, 40
    call GoToXY
    mov eax, white + (black * 16)
    call SetTextColor
    mWrite "PAUSED - Press 'p' to resume "
    jmp checkInput

unpause:
    ; Clear pause message when unpausing
    mov dh, 30
    mov dl, 40
    call GoToXY
    mWrite "                           " ; Erase pause message      
    jmp checkInput

shoot:
    ; Call the FireBall function to shoot
    call FireBall
    ; Update the score
    mov al, score  
    inc al            
    mov score, al 
    ; Display updated score
    mov dl, 27
    mov dh, 2
    call Gotoxy
    mov eax, Green + (black * 16)
    call SetTextColor
    mov al, score
    call WriteDec

chosen:
    ; Update and print the player character
   call PrintPlayer
    ; Move the player to the next position
call MovePlayer
    ret
MovePlayer ENDP


InitialiseScreen PROC
    ; Draw the level layout at the start
    call DrawWall

    ; Set the initial player cannon position
    call PrintPlayer

    ret
InitialiseScreen ENDP

InitialiseScreen2 PROC
    ; Draw the level layout at the start
    call DrawWall2

    ; Set the initial player cannon position
    call PrintPlayer
    
    ret
InitialiseScreen2 ENDP

InitialiseScreen3 PROC
    ; Draw the level layout at the start
    call DrawWall3

    ; Set the initial player cannon position
    call PrintPlayer

    ret
InitialiseScreen3 ENDP

main PROC
    call DrawMenu

    exit
main ENDP
END main

; This segment was written inside the main procedure in the original skeleton code. i do not know what these functions do, as i did not understand the "emitter" variable.
Temp PROC
    ; Main loop for player movement and updates
    main_loop:
        call check_for_key_press
        call update_emitter
        call fire    ; Call the fire procedure
        jmp main_loop

    ret
Temp ENDP

; ---------------------------------------------------------------------------------------------------------------------------------
; i have not called these functions. try to understand them before implementing them. these functions are untouched by me(i think).
update_emitter PROC
    ; Update the emitter symbols to animate the line
    push ax
    push cx
    push dx

    mov cx, 80           ; Number of columns (console width)
    mov dl, emitter_col
    mov dh, emitter_row

    ; Redraw emitter with updated colors
emitter_update_loop:
    ; Alternate emitter colors between green and red
    cmp al, emitter_color1
    jne set_green_color
    mov al, emitter_color2
    jmp draw_symbol

set_green_color:
    mov al, emitter_color1

draw_symbol:
    mov al, emitter_symbol
    call Gotoxy
    call WriteChar

    inc dl               ; Move to the next column
    cmp dl, 80           ; Wrap around at the end of the row
    jne emitter_update_loop
    mov dl, emitter_col  ; Reset column

    pop dx
    pop cx
    pop ax
    ret
update_emitter ENDP

; i have not called this function
draw_emitter PROC
    ; Draw the emitter with alternating colors
    push ax
    push cx
    push dx

    mov cx, 119          ; Number of columns (console width)
    mov dl, emitter_col
    mov dh, emitter_row

emitter_loop:
    ; Alternate emitter colors between green and red
    mov al, emitter_color1
    call SetTextColor

    mov al, emitter_symbol
    call Gotoxy
    call WriteChar

    ; Toggle color for the next symbol
    cmp al, emitter_color1
    jne set_green
    mov al, emitter_color2
    jmp next_symbol

set_green:
    mov al, emitter_color1

next_symbol:
    inc dl               ; Move to the next column
    cmp dl, 119          ; Wrap around at the end of the row
    jne emitter_loop
    mov dl, emitter_col  ; Reset column

    pop dx
    pop cx
    pop ax
    ret
draw_emitter ENDP