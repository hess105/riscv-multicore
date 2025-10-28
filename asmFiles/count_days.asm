org 0x0000

halt
# # Must multiply 2 unsigned words
# # Use stack pointer register sp(2)
# # Initialize stack to 0xFFFC

# # x0 is zero
# # x1 is return address
# # x2 is stack pointer

# li x2, 0xFFFC # load sp
# li x18, 0xFFFC # ...

# ### VARIABLE ENTRY ###

# li x19, 0x0008 # CURRENT MONTH ENTRY [0x0001 - 0x001F]
# li x20, 0x07E9 # CURRENT YEAR ENTRY [0x07E9]
# li x21, 0x0016 # CURRENT DAY ENTRY [0x0001 - 0x000C]

# addi t0, x19, -1 # current month - 1
# push t0

# addi t0, x0, 30
# push t0

# # Call for multiplication
# jal ra, setup

# pop x10 # Store result in t0

# addi t1, x20, -2000 # current year - 2000

# push t1

# li t1, 365

# push t1

# jal ra, setup

# # ...

# pop x11

# add t3, x10, x11

# add x31, t3, x21

# halt

# ### MULTI SUBROUTINE ###
# setup:
#     # Assign counter [t0] to zero
#     li t0, 0x0000

#     # Assign temp result [t4] to zero
#     li t3, 0x0000

#     # Pop two targets off the stack
#     pop t1
#     pop t2

#     # Conditional check to ensure count is right
#     blt t0, t2, loop # if t0 < t2 then loop

#     push t3

#     # If t2 is zero, we exit
#     j exit  # jump to exit
    
# loop:

#     # If t2 is still larger than the count, we can do this
#     add t3, t3, t1 # t3 = t3 + t1
#     addi t0, t0, 1 # t0 = t0 + 1

#     # If t0 is still not equal to t2, go back to the start
#     bne t0, t2, loop # if t0 != t2 then loop

#     # If t0 does now equal t2, we can exit
#     push t3

#     j exit  # jump to exit
    
# exit:
#     # check to see if stack has more than 1 item in it

#     addi t0, x18, -4 # t0 = x18 + imm
#     bne t0, x2, setup # if t0 != x2 then setup

#     jalr zero, 0(ra)
