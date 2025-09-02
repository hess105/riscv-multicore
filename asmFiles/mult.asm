# Must multiply 2 unsigned words
# Use stack pointer register sp(2)
# Initialize stack to 0xFFFC

# x0 is zero
# x1 is return address
# x2 is stack pointer

li x2, 0xFFFC # load sp
li t6, 0xFFFC # ...

# Push first number to multiply
li t0, 0x0001
push t0

# Push second number to mulitply
li t0, 0x0002
push t0

# Push third number to multiple
li t0, 0x00FF
push t0

# If things are present in the stack, go to the setup
blt x2, t6, setup # if x2 < t6 then setup

setup:
    # Assign counter [t0] to zero
    li t0, 0x0000

    # Assign temp result [t4] to zero
    li t4, 0x0000

    # Pop two targets off the stack
    pop t1
    pop t2

    # Conditional check to ensure count is right
    blt t0, t2, loop # if t0 < t2 then loop

    # If t2 is zero, we exit
    j exit  # jump to exit
    

loop:

    # If t2 is still larger than the count, we can do this
    add t4, t4, t1 # t4 = t4 + t1
    addi t0, t0, 1 # t0 = t0 + 1

    # If t0 is still not equal to t2, go back to the start
    bne t0, t2, loop # if t0 != t2 then loop

    # If t0 does now equal t2, we can exit
    push t4

    j exit  # jump to exit
    
exit:
    # check to see if stack has more than 1 item in it

    addi t0, t6, -4 # t0 = t6 + imm
    bne t0, x2, setup # if t0 != x2 then setup

    pop t5
    
    halt
