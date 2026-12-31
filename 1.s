		AREA    PROJECT2, CODE, READONLY
        ENTRY	
		EXPORT  __main

__main	PROC

; INITIALIZE LIST POINTER			; Calculate the area of each robot part and 
									; stores the result into UNSORTED_LIST
									
		LDR     R0, =UNSORTED_LIST	; Load base address of UNSORTED_LIST into R0
        MOV     R1, #0				; Initialise list (UNSORTED_LIST) offset index,R1 to 0
									
		; 1. THE BOW (Combined 2 Triangles) 
        MOV     R2, #25           	; Load Left Triangle Base (25cm) into R2
        MOV     R3, #22           	; Load Left Triangle Height (22cm) into R3
        BL      TRIANGLE_AREA     	; Call subroutine to calculate triangle area
        MOV     R11, R4            	; Backup Left Triangle area into R11
        
        MOV     R2, #18         	; Load Right Triangle Base (18cm) into R2
        MOV     R3, #22         	; Load Right Triangle Height (22cm) into R3
        BL      TRIANGLE_AREA      	; Call subroutine, store area result into R4
        ADD     R4, R4, R11        	; Combine both triangle areas
        STR     R4, [R0]      		; Store Total Bow area into UNSORTED_LIST at R0
			
		; 2-7. THE ANTENNAE (6 Separate Squares)
        MOV     R2, #38				; Load Right Antenna Part 1 side length (38cm) into R2
        BL      SQUARE_AREA			; Call subroutine to calculate square area
        STR     R4, [R0, #4]		; Store Right Antenna Part 1 into UNSORTED_LIST at R0 + 4 bytes but R0 remains unchanged

        MOV     R2, #34				; Load Right Antenna Part 2 side length (34cm) into R2
        BL      SQUARE_AREA			; Call subroutine to calculate square area
        STR     R4, [R0, #8]		; Store Right Antenna Part 2 into UNSORTED_LIST at R0 + 8 bytes but R0 remains unchanged

        MOV     R2, #26				; Load Right Antenna Part 3 side length (26cm) into R2
        BL      SQUARE_AREA			; Call subroutine to calculate square area
        STR     R4, [R0, #12]		; Store Right Antenna Part 3 into UNSORTED_LIST at R0 + 12 bytes but R0 remains unchanged

        MOV     R2, #14            	; Load Right Antenna Part 4 side length (14cm) into R2
        BL      SQUARE_AREA			; Call subroutine to calculate square area
        STR     R4, [R0, #16]		; Store Right Antenna Part 4 into UNSORTED_LIST at R0 + 16 bytes but R0 remains unchanged
		
		MOV     R2, #38				; Load Left Antenna Part 1 side length (38cm) into R2
        BL      SQUARE_AREA			; Call subroutine to calculate square area
        STR     R4, [R0, #20]		; Store Left Antenna Part 1 into UNSORTED_LIST at R0 + 20 bytes but R0 remains unchanged

        MOV     R2, #34				; Load Left Antenna Part 2 side length (34cm) into R2
        BL      SQUARE_AREA			; Call subroutine to calculate square area
        STR     R4, [R0, #24]		; Store Left Antenna Part 2 into UNSORTED_LIST at R0 + 24 bytes but R0 remains unchanged

		; 8. THE FACE (Rectangle)	
        MOV     R2, #92				; Load Face Width (92cm) into R2
        MOV     R3, #55				; Load Face Height (55cm) into R3
        BL      RECT_AREA			; Call subroutine to calculate Face area
        STR     R4, [R0, #28]!		; Update R0 to 28 and store Face area into UNSORTED_LIST at R0

		; 9. THE BODY (Trapezoid)
        MOV     R2, #70				; Load Trapezoid Top Base into (70cm) into R2
        MOV     R3, #150			; Load Trapezoid Bottom Base into (150cm) into R3
        MOV     R5, #105			; Load Trapezoid Vertical Height into (105cm) into R5
        BL      TRAP_AREA			; Call subroutine to calculate Trapezoid area
        STR     R4, [R0, #4]!		; Update R0 to 32 and store Trapezoid area into UNSORTED_LIST at R0

		; 10. THE ARMS (Combined 2 Rectangles)
		ADD		R0, R0, #4			; Update R0 = R0 + 4 = 36
        MOV     R2, #24				; Load Arm Width (24cm) into R2
        MOV     R3, #58				; Load Arm Height (58cm) into R3
        BL      RECT_AREA         	; Call subroutine to calculate Arm area
        LSL     R4, R4, #1         	; Logical Shift Left by 1 to multiply the Arm area by 2
        STR     R4, [R0], #4		; Store the total Arms area into UNSORTED_LIST at R0(36) and update R0 = R0 + 4 (40)

		; 11. THE LEGS (Combined 2 Rectangles)
        MOV     R2, #30				; Load Leg Width (30cm) into R2
        MOV     R3, #130			; Load Leg Height (130cm) into R3
        BL      RECT_AREA          	; Call subroutine to calculate Leg area
        LSL     R4, R4, #1         	; Logical Shift Left by 1 to multiply the Leg area by 2
        STR     R4, [R0], #4		; Store the total Legs area into UNSORTED_LIST at R0(40) and update R0 = R0 + 4 (44)

; COPY TO SORTED_LIST & SORT		; Copy the 11 areas to a new array
									; Then sorts them descendingly

		LDR		R0, =UNSORTED_LIST	; Load base address of UNSORTED_LIST into R0
		LDR		R8, =SORTED_LIST	; Load base address of SORTED_LIST into R8
		MOV		R9, #0				; Initialise list (SORTED_LIST) offset index,R9 to 0 as loop counter
COPY_TO_SORTED
		LDR		R10, [R0, R9]		; Load areas from UNSORTED_LIST
		STR		R10, [R8, R9]		; Store areas into SORTED_LIST
		ADD		R9, R9,#4			; Increment memory offset by 4 bytes (1 word)
		CMP     R9, #44           	; Check if 11 areas are copied (11 x 4 = 44)
        BLT     COPY_TO_SORTED		; Repeat the loop if not done
		
		LDR		R0, =SORTED_LIST	; Point R0 to SORTED_LIST
        BL      SORT_DESC          	; Call subroutine to perform the sorting


; FIND SMALLEST VALUE				; Locate the smallest area from the end of the sorted array

        LDR     R6, [R0, #40]      	; Load the last area (11th element which offset 40) into R6 


; COPY TO FINAL_LIST & INSERT		; Copy sorted data to final array and insert new data

		LDR		R0, =SORTED_LIST	; Load base address of SORTED_LIST into R0
		LDR		R8, =FINAL_LIST		; Load base address of FINAL_LIST into R8
		MOV		R9, #0				; Initialise list (FINAL_LIST) offset index,R9 to 0 as loop counter
COPY_TO_FINAL
		LDR		R10, [R0, R9]		; Load areas from SORTED_LIST
		STR		R10, [R8, R9]		; Store areas to FINAL_LIST
		ADD		R9, R9,#4			; Increment memory offset by 4 bytes (1 word)
		CMP     R9, #44            	; Check if 11 areas are copied (11 x 4 = 44)
        BLT     COPY_TO_FINAL		; Repeat the loop if not done
		
		LDR		R0, =FINAL_LIST		; Load base address of FINAL_LIST into R0	
		MOV     R1, #44            	; Start inserting at the 12th slot (Offset 44)
		
        MOV     R7, #556          	; Load newAreaPartA (556 cm^2) into R7
        BL      SEARCH_INSERT    	; Call subroutine to check and insert
		
        MOV     R7, #628          	; Load newAreaPartB (628 cm^2) into R7
        BL      SEARCH_INSERT		; Call subroutine to check and insert

STOP    B STOP						; Terminate the program safely
		ENDP

; SUBROUTINES


TRIANGLE_AREA	PROC
        MUL     R4, R2, R3			; R4 = Base x Width
        LSR     R4, R4, #1			; R4 = R4 / 2 (Logical Shift Right by 1 bit)
        BX      LR					; Return to calling code
		ENDP
			
SQUARE_AREA	PROC
        MUL     R4, R2, R2			; R4 = Side x Side
        BX      LR					; Return to calling code
		ENDP
			
RECT_AREA PROC
        MUL     R4, R2, R3			; R4 = Width x Height		
        BX      LR					; Return to calling code
		ENDP
			
TRAP_AREA PROC
        PUSH    {R6}				; Push R6 to stack to preserve original value
        ADD     R6, R2, R3			; R6 = Top Base + Bottom Base
        MUL     R6, R6, R5			; R6 = (Top Base + Bottom Base) x Vertical Height
        LSR     R4, R6, #1			; R4 = R6 / 2 (Logical Shift Right by 1 bit)
        POP     {R6}				; Pop original value back into R6
        BX      LR					; Return to calling code
		ENDP
			
SORT_DESC	PROC					; Implementing a Bubble Sort algo for descending order
        MOV     R8, #0				; Initialise outer loop counter,R8 to 0
OUT_LP
        MOV     R9, #0				; Initialise inner loop offset,R9 to 0
IN_LP
        LDR     R2, [R0, R9]		; Load the current area into R2
        ADD     R10, R9, #4			; Calculate offset for next element
        LDR     R3, [R0, R10]		; Load the next element into R3
        CMP     R2, R3				; Compare current and next areas
        BGE     NO_SWAP				; Skip if ordered
        STR     R3, [R0, R9]		; Store R3 at current position
        STR     R2, [R0, R10]		; Store R2 at next position
NO_SWAP
        ADD     R9, R9, #4			; Increase inner loop offset by 4 bytes
        CMP     R9, #40            	; Check if end of array is reached
        BLT     IN_LP				; Repeat inner loop
        ADD     R8, R8, #1			; Increase outer loop counter by 1
        CMP     R8, #11				; Check if 11 passes are complete
        BLT     OUT_LP				; Repeat outer loop
        BX      LR					; Return to calling code
		ENDP
			
SEARCH_INSERT PROC					; Searches array for duplicate before appending new value at the end
        MOV     R9, #0            	; Initialise search index to 0
SRCH_LP
        CMP     R9, R1            	; Compare current index with end of list
        BGE     INSERT_VAL         	; If we reached the end, go to insert
        
        LDR     R2, [R0, R9]       	; Load existing area
        CMP     R2, R7             	; Does it match the new area?
        BEQ     DONE_SRCH          	; If yes, exit (don't add duplicate)
        
        ADD     R9, R9, #4         	; Increment search index by 4 bytes
        B       SRCH_LP            	; Repeat loop

INSERT_VAL
        STR     R7, [R0, R1]       	; Store the new area at the current end
        ADD     R1, R1, #4         	; Increase list boundary by 4 bytes for next insertion
        
DONE_SRCH
        BX      LR					; Return to calling code
		ENDP

				AREA	DATA, DATA, READWRITE
UNSORTED_LIST	DCD		0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	  		; Space for the 11 original areas (11 x 4 = 44 bytes)
SORTED_LIST		DCD		0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0			; Space for the sorted version
FINAL_LIST		DCD		0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0  	; Space for the 11 areas + 2 new inserted areas
				END
														
														