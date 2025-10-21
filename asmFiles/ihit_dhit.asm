org   0x0000

addi t0, t0, 0xFC // store address
addi t3, x0, 0
addi t4, x0, 3

loop:

addi t3, t3, 1

// Write DEAD_BEEF to way0
addi t1, t1, 0xDEADBEEF

sw t1, 0(t0) // store

beq t3, t4, exit

jal loop

exit:
halt


