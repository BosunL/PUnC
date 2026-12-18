; max.asm: find the largest number in an array (LC-3 subset run on PUnC)
; This is an annotated listing (the line numbers are addresses), not assembler input;
; max.hex holds the same program as machine code, one 16-bit word per line.
; Result: 19 (x0013) is stored at address 26 after 57 instructions.

; INITIAL BLOCK
/*0:*/  LEA R1, #18       ; R1 = address of the first array element (19)
/*1:*/  LEA R5, #5        ; R5 = address where the loop starts (7)
/*2:*/  LD  R2, #22       ; R2 = array length, read from address 25
/*3:*/  AND R4, R4, #0    ; clear R4 (0 AND anything is 0)
/*4:*/  LDR R0, R1, #0    ; R0 = first element, the max so far
/*5:*/  ADD R1, R1, #1    ; move the index to the next element
/*6:*/  ADD R2, R2, #-1   ; one fewer element left to check

; LOOP
/*7:*/  BRz #9            ; counter hit 0? we're done: jump to 17
/*8:*/  LDR R3, R1, #0    ; R3 = current element
/*9:*/  NOT R4, R0        ; flip every bit of the max...
/*10:*/ ADD R4, R4, #1    ; ...and add 1, so R4 = -max (two's complement)
/*11:*/ ADD R4, R3, R4    ; R4 = current - max
/*12:*/ BRnz #1           ; not bigger? skip the update
/*13:*/ ADD R0, R3, #0    ; new max: R0 = current element
/*14:*/ ADD R1, R1, #1    ; next index
/*15:*/ ADD R2, R2, #-1   ; decrement the counter
/*16:*/ JMP R5            ; back to the top of the loop

; END
/*17:*/ ST R0, #8         ; store the max at address 26
/*18:*/ HALT

; DATA
/*19:*/ .FILL x0005       ; array[0]
/*20:*/ .FILL x000C       ; array[1]
/*21:*/ .FILL x0003       ; array[2]
/*22:*/ .FILL x0013       ; array[3]  <- the max (19)
/*23:*/ .FILL x0007       ; array[4]
/*24:*/ .FILL x0008       ; array[5]
/*25:*/ .FILL x0006       ; array length
/*26:*/ .FILL x0000       ; the result goes here
