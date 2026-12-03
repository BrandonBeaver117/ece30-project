// ========================================================================================
//     TEAM  INFO
// Group member 1 name: Alex 
// Group member 1 PID: A17728791
// Group member 2 name: Brandon Nguyen
// Group member 2 PID: A19006487
// Group member 2 TSN: 200341490
// ========================================================================================

// ========================================================================================
// This is the data loading and memory allocation code. DO NOT MODIFY.
// You can edit or run your own test cases by modifying the .txt data files
// ========================================================================================
// Load the input arrays and parameters from the data file
LDA     X0, weights
LDA     X1, values
LDA     X2, n
LDUR    X2, [X2, #0]        // load n
LDA     X3, capacity
LDUR    X3, [X3, #0]        // load capacity

// Allocate the memo table and the selected array in the data segment.
// dynmem marks the first free word after the input data:
//   memo     = dynmem                                   ((n + 1) * (capacity + 1) words)
//   selected = dynmem + (n + 1) * (capacity + 1) * 8    (n words)
LDA     X4, dynmem          // memo starts at the first free word
ADDI    X9, X2, #1          // n + 1 rows
ADDI    X10, X3, #1         // capacity + 1 columns
MUL     X9, X9, X10         // number of memo entries
LSL     X9, X9, #3          // memo size in bytes
ADD     X5, X4, X9          // selected starts right after memo

        BL     runCargoSelection

        STOP

// ========================================================================================




////////////////////////////////
//                            //
//     runCargoSelection      //
//                            //
////////////////////////////////
runCargoSelection:
        // This function is provided. DO NOT MODIFY.
        //  Input:
        //  X0: The address of (pointer to) the weights array.
        //  X1: The address of (pointer to) the values array.
        //  X2: The number of items (n).
        //  X3: The capacity.
        //  X4: The address of (pointer to) the memo table.
        //  X5: The address of (pointer to) the selected array.
        //
        //  Output:
        //  X0: The maximum total value.
        //  Prints the maximum value, the selected array, and the selected item count.

        SUBI   SP, SP, #80
        STUR   FP, [SP, #0]
        STUR   LR, [SP, #8]
        STUR   X19, [SP, #16]
        STUR   X20, [SP, #24]
        STUR   X21, [SP, #32]
        STUR   X22, [SP, #40]
        STUR   X23, [SP, #48]
        STUR   X24, [SP, #56]
        STUR   X25, [SP, #64]
        STUR   X26, [SP, #72]
        ADDI   FP, SP, #72

        ADD    X19, X0, XZR       // weights
        ADD    X20, X1, XZR       // values
        ADD    X21, X2, XZR       // n
        ADD    X22, X3, XZR       // capacity
        ADD    X23, X4, XZR       // memo
        ADD    X24, X5, XZR       // selected
        ADDI   X25, X22, #1       // stride = capacity + 1

        // Initialize memo: row 0 and column 0 are 0, all other entries are -1
        ADDI   X9, XZR, #0        // i = 0
        ADD    X11, X23, XZR      // X11 = address of memo[0][0]
        SUBI   X13, XZR, #1       // X13 = -1 ("not computed" marker)
rcs_rowLoop:
        SUBS   XZR, X9, X21
        B.GT   rcs_initDone       // stop when i > n
        ADDI   X10, XZR, #0       // c = 0
rcs_colLoop:
        SUBS   XZR, X10, X22
        B.GT   rcs_rowDone        // stop when c > capacity
        ADD    X12, X13, XZR      // entry = -1 by default
        CBZ    X9, rcs_baseEntry  // row 0 is a base case
        CBNZ   X10, rcs_store     // column 0 is a base case
rcs_baseEntry:
        ADD    X12, XZR, XZR      // entry = 0 for base cases
rcs_store:
        STUR   X12, [X11, #0]     // memo[i][c] = entry
        ADDI   X11, X11, #8       // move to the next entry (row-major)
        ADDI   X10, X10, #1       // c++
        B      rcs_colLoop
rcs_rowDone:
        ADDI   X9, X9, #1         // i++
        B      rcs_rowLoop
rcs_initDone:

        // Clear the selected array
        ADDI   X9, XZR, #0        // j = 0
        ADD    X11, X24, XZR      // X11 = address of selected[0]
rcs_clearLoop:
        SUBS   XZR, X9, X21
        B.GE   rcs_clearDone      // stop when j >= n
        STUR   XZR, [X11, #0]     // selected[j] = 0
        ADDI   X11, X11, #8       // move to the next entry
        ADDI   X9, X9, #1         // j++
        B      rcs_clearLoop
rcs_clearDone:

        // best = solveKnapsack(weights, values, n, capacity, memo, stride)
        ADD    X0, X19, XZR
        ADD    X1, X20, XZR
        ADD    X2, X21, XZR
        ADD    X3, X22, XZR
        ADD    X4, X23, XZR
        ADD    X5, X25, XZR
        BL     solveKnapsack
        ADD    X26, X0, XZR       // keep best across the next call

        // count = recoverSelection(weights, values, n, capacity, memo, stride, selected)
        ADD    X0, X19, XZR
        ADD    X1, X20, XZR
        ADD    X2, X21, XZR
        ADD    X3, X22, XZR
        ADD    X4, X23, XZR
        ADD    X5, X25, XZR
        ADD    X6, X24, XZR
        BL     recoverSelection
        ADD    X25, X0, XZR       // keep the selected count (stride no longer needed)

        // Print the maximum value
        ADDI   X10, XZR, #10      // newline character
        ADDI   X11, XZR, #32      // space character
        PUTINT X26
        PUTCHAR X10

        // Print the selected array
        ADDI   X9, XZR, #0        // j = 0
        ADD    X12, X24, XZR      // address of selected[0]
rcs_printLoop:
        SUBS   XZR, X9, X21
        B.GE   rcs_printDone      // stop when j >= n
        LDUR   X13, [X12, #0]     // selected[j]
        PUTINT X13
        PUTCHAR X11
        ADDI   X12, X12, #8
        ADDI   X9, X9, #1         // j++
        B      rcs_printLoop
rcs_printDone:
        PUTCHAR X10

        // Print the selected item count
        PUTINT X25
        PUTCHAR X10

        ADD    X0, X26, XZR       // return the maximum value
        LDUR   X26, [SP, #72]
        LDUR   X25, [SP, #64]
        LDUR   X24, [SP, #56]
        LDUR   X23, [SP, #48]
        LDUR   X22, [SP, #40]
        LDUR   X21, [SP, #32]
        LDUR   X20, [SP, #24]
        LDUR   X19, [SP, #16]
        LDUR   LR, [SP, #8]
        LDUR   FP, [SP, #0]
        ADDI   SP, SP, #80
        BR     LR





////////////////////////////////
//                            //
//           max2             //
//                            //
////////////////////////////////
max2:
        //  Input:
        //  X0: The first value (a).
        //  X1: The second value (b).
        //
        //  Output:
        //  X0: The larger of a and b.

        //YOUR CODE STARTS HERE

        //Compare the values in X0 and X1 and set flags for zero/nonzero outcome
        SUBS X31, X0, X1

        //Set up a branch for if the value in X0 is greater
        B.GT agreater

        //Setting X0 equal to the value in X1 if it is greater
        ADDI X0,X1,#0

        //Jumping to return to the link register if X0 is greater
        agreater:
        BR     LR                 // placeholder so the file loads; replace with your code


        //YOUR CODE ENDS HERE





////////////////////////////////
//                            //
//        getMemoAddr         //
//                            //
////////////////////////////////
getMemoAddr:
        //  Input:
        //  X0: The address of (pointer to) the memo table.
        //  X1: The number of available items i (row).
        //  X2: The remaining capacity (column).
        //  X3: The row stride of the memo table.
        //
        //  Output:
        //  X0: The address of the memo entry at (i, capacity).

        //YOUR CODE STARTS HERE

        // i * stride ==> getting the row
        MUL X9, X1, X3

        // Adding current capacity to get the item count that moves us to right col
        // X9 = (i * stride) + capacity
        ADD X9, X9, X2
        
        // Load 8 into temp variable (X10)
        ADDI X10, XZR, #8

        // Multiplying item count by 8 (to transform into bytes)
        // X9 = (i * stride + capacity) * 8
        MUL X9, X9, X10

        // memo pointer is in X0, and return is in X0, so to update memo pointer
        // We add our byte offset directly to X0
        ADD X0, X0, X9

        BR     LR                 // placeholder so the file loads; replace with your code


        //YOUR CODE ENDS HERE





////////////////////////////////
//                            //
//       solveKnapsack        //
//                            //
////////////////////////////////
solveKnapsack:
        //  Input:
        //  X0: The address of (pointer to) the weights array.
        //  X1: The address of (pointer to) the values array.
        //  X2: The number of available items i.
        //  X3: The remaining capacity.
        //  X4: The address of (pointer to) the memo table.
        //  X5: The row stride of the memo table.
        //
        //  Output:
        //  X0: The maximum value F(i, capacity).

        //YOUR CODE STARTS HERE
        SUBI SP, SP, #80 // make room for 10 words on the stack
        STUR FP, [SP, #0] // save caller's frame pointer
        STUR LR, [SP, #8] // save return address (we make calls)
        STUR X19, [SP, #16] // save callee-saved registers we will use
        STUR X20, [SP, #24] // (each is restored before returning)
        STUR X21, [SP, #32] // X21 will hold i
        STUR X22, [SP, #40] // X22 will hold capacity
        STUR X23, [SP, #48] // X23 will hold memo
        STUR X24, [SP, #56] // X24 will hold stride
        STUR X25, [SP, #64] // X25 will hold slot (memo entry address)
        STUR X26, [SP, #72] // X26 will hold skip (exclude result)
        ADDI FP, SP, #72 // set up our frame pointer

        ADD X19, X0, XZR // X19 = weights pointer
        ADD X20, X1, XZR // X20 = values pointer
        ADD X21, X2, XZR // X21 = i
        ADD X22, X3, XZR // X22 = remaining capacity
        ADD X23, X4, XZR // X23 = memo pointer
        ADD X24, X5, XZR // X24 = stride

        // slot = getMemoAddr(memo, i, capacity, stride)
        ADD X0, X23, XZR // arg 1: memo
        ADD X1, X21, XZR // arg 2: i
        ADD X2, X22, XZR // arg 3: capacity
        ADD X3, X24, XZR // arg 4: stride
        BL getMemoAddr // X0 = address of memo[i][capacity]
        ADD X25, X0, XZR // X25 = slot, kept across recursive calls

        LDUR X9, [X25, #0] // X9 = current memo entry
        ADDI X10, X9, #1 // X10 = entry + 1, which is 0 only if entry == -1
        CBNZ X10, sk_cached // entry != -1, so already computed: return it

        CBZ X21, sk_base // base case: i == 0
        CBZ X22, sk_base // base case: capacity == 0

        // Option 1: skip = solveKnapsack(weights, values, i - 1, capacity, memo, stride)
        ADD X0, X19, XZR // arg 1: weights
        ADD X1, X20, XZR // arg 2: values
        SUBI X2, X21, #1 // arg 3: i - 1
        ADD X3, X22, XZR // arg 4: same capacity (item excluded)
        ADD X4, X23, XZR // arg 5: memo
        ADD X5, X24, XZR // arg 6: stride
        BL solveKnapsack // X0 = F(i - 1, capacity)
        ADD X26, X0, XZR // X26 = skip, best so far

        // Check whether item i - 1 fits: weights[i - 1] <= capacity
        SUBI X9, X21, #1 // X9 = i - 1 (index of the current item)
        LSL X9, X9, #3 // byte offset of weights[i - 1]
        ADD X10, X19, X9 // address of weights[i - 1]
        LDUR X11, [X10, #0] // X11 = weight of current item
        SUBS XZR, X11, X22 // compare weight with capacity (signed): w - cap
        B.GT sk_store // item too heavy, so best = skip (already in X26)

        // Option 2: take = values[i - 1] + solveKnapsack(..., i - 1, capacity - w, ...)
        ADD X0, X19, XZR // arg 1: weights
        ADD X1, X20, XZR // arg 2: values
        SUBI X2, X21, #1 // arg 3: i - 1
        SUB X3, X22, X11 // arg 4: capacity - weights[i - 1]
        ADD X4, X23, XZR // arg 5: memo
        ADD X5, X24, XZR // arg 6: stride
        BL solveKnapsack // X0 = F(i - 1, capacity - w)

        SUBI X9, X21, #1 // recompute i - 1 (temps were clobbered by the call)
        LSL X9, X9, #3 // byte offset of values[i - 1]
        ADD X10, X20, X9 // address of values[i - 1]
        LDUR X10, [X10, #0] // X10 = value of current item
        ADD X1, X0, X10 // arg 2 of max2: take = value + F(i - 1, cap - w)
        ADD X0, X26, XZR // arg 1 of max2: skip
        BL max2 // X0 = max(skip, take)
        ADD X26, X0, XZR // X26 = best

sk_store:
        STUR X26, [X25, #0] // memo[i][capacity] = best
        ADD X0, X26, XZR // return best
        B sk_return // go restore registers

sk_base:
        STUR XZR, [X25, #0] // base case: store 0 in the memo entry
        ADD X0, XZR, XZR // return 0
        B sk_return // go restore registers

sk_cached:
        LDUR X0, [X25, #0] // return the stored value directly

sk_return:
        LDUR X26, [SP, #72] // restore saved registers in reverse order
        LDUR X25, [SP, #64] // restore X25
        LDUR X24, [SP, #56] // restore X24
        LDUR X23, [SP, #48] // restore X23
        LDUR X22, [SP, #40] // restore X22
        LDUR X21, [SP, #32] // restore X21
        LDUR X20, [SP, #24] // restore X20
        LDUR X19, [SP, #16] // restore X19
        LDUR LR, [SP, #8] // restore return address
        LDUR FP, [SP, #0] // restore caller's frame pointer
        ADDI SP, SP, #80 // pop the stack frame
        BR LR // return to caller

        //YOUR CODE ENDS HERE





////////////////////////////////
//                            //
//      recoverSelection      //
//                            //
////////////////////////////////
recoverSelection:
        //  Input:
        //  X0: The address of (pointer to) the weights array.
        //  X1: The address of (pointer to) the values array.
        //  X2: The number of items (n).
        //  X3: The capacity.
        //  X4: The address of (pointer to) the memo table.
        //  X5: The row stride of the memo table.
        //  X6: The address of (pointer to) the selected array (all zeros on entry).
        //
        //  Output:
        //  X0: The number of selected items.

        //YOUR CODE STARTS HERE
        //Allocating 
        SUBI SP, SP, #88
        STUR FP, [SP,#0]
        STUR LR, [SP,#8]
        STUR X19,[SP,#16]
        STUR X20,[SP,#24]
        STUR X21,[SP,#32]
        STUR X22,[SP,#40]
        STUR X23,[SP,#48]
        STUR X24,[SP,#56]
        STUR X25,[SP,#64]
        STUR X26,[SP,#72]

        ADDI FP, SP, #80


        //Initializing selectedCount, saving it in saved register X19
        ADDI X19,XZR,#0

        //Setting i equal to n, and storing the value of X2 into X20
        ADDI X20,X2,#0

        //Setting X21 equal to capacity 
        ADDI X21,X3,#0

        //====================
        // Storing desired values out from input registers into saved registers

        // Saving weights array pointer into X22
        ADDI X22,X0,#0 

        // Saving values array pointer into X23
        ADDI X23,X1,#0 

        // Saving memo table pointer into X24
        ADDI X24,X4,#0 

        // Saving row stride into X25
        ADDI X25,X5,#0 

        // Saving selected array pointer into X26
        ADDI X26,X6,#0 
        

        //while loop
        rs_while:
        // The while loop only runs if i > 0 AND capacity > 0
        // Therefore, if either condition is false, we must break out of while
        // We check if either i <= 0, or capacity <= 0, we break out of while
       
        // If i <= 0, branch to end
        SUBIS XZR,X20,#0
        B.LE rs_end

        // If capacity <= 0, branch to end
        SUBIS XZR,X21,#0
        B.LE rs_end


        // Setting up best's solveKnapsack:
        // Moving weights pointer into X0
        ADDI X0, X22, #0

        // Moving values pointer into X1
        ADDI X1, X23, #0

        // Moving i into X2
        ADDI X2, X20, #0

        // Moving capacity into X3
        ADDI X3, X21, #0

        // Moving memo pointer into X4
        ADDI X4, X24, #0

        // Moving stride into X5
        ADDI X5, X25, #0

        // Calling best's solveKnapsack
        BL solveKnapsack

        // Storing best (the output is in X0) onto the stack
        STUR X0, [SP, #80]


        // Setting up skip's solveKnapsack:
        // Moving weights pointer into X0
        ADDI X0, X22, #0

        // Moving values pointer into X1
        ADDI X1, X23, #0

        // Moving i - 1 into X2
        SUBI X2, X20, #1

        // Moving capacity into X3
        ADDI X3, X21, #0

        // Moving memo pointer into X4
        ADDI X4, X24, #0

        // Moving stride into X5
        ADDI X5, X25, #0

        // Calling skip's solveKnapsack
        // skip (the output) is stored in X0
        BL solveKnapsack

        
        // Load best into temporary register
        LDUR X9, [SP, #80]

        // IF STATEMENT
        // Check if best > skip
        SUBS XZR, X9, X0

        // If best is not > skip, we branch to the increment part of the while loop (the last part)
        // Best is not > skip when best <= skip
        B.LE rs_increment

        // If best > skip then, 
        // creating i - 1
        SUBI X10, X20, #1
        // Creating byte offset (multiply by 8)
        LSL X10, X10, #3

        // Finding selected address (pointer + offset)
        ADD X11, X26, X10

        // Creating constant 1
        ADDI X12, XZR, #1

        // selected[i - 1] = 1
        // Write 1 to address at X11
        STUR X12, [X11, #0]

        // Finding weight address (pointer + same offset)
        ADD X13, X22, X10

        // Storing value of weight[i -1] into X14
        LDUR X14, [X13, #0]

        // capacity -= weights[i-1]
        SUB X21, X21, X14

        // selectedCount++
        ADDI X19, X19, #1



        rs_increment:
        // i--
        SUBI X20, X20, #1

        // Go back to top of while
        B rs_while


        // Cleanup and end of function
        rs_end: 
        // Return selected count by saving selected count to X0
        ADDI X0, X19, #0

        // Restore registers
        LDUR FP, [SP,#0]
        LDUR LR, [SP,#8]
        LDUR X19,[SP,#16]
        LDUR X20,[SP,#24]
        LDUR X21,[SP,#32]
        LDUR X22,[SP,#40]
        LDUR X23,[SP,#48]
        LDUR X24,[SP,#56]
        LDUR X25,[SP,#64]
        LDUR X26,[SP,#72]

        ADDI SP, SP, #88

        BR     LR                 // placeholder so the file loads; replace with your code


                //YOUR CODE ENDS HERE
