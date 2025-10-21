org   0x0000

// We want to write two different datasets to the same index
// to ensure we distribute across the two ways

// DCache ONLY

// We will write to index0

// Write DEAD_BEEF to way0
addi t0, t0, 0xF // store address
addi t1, t1, 0xDEADBEEF

sw t1, 0(t0) // store

// Write CODE_CODE to way1
addi t0, t0, -8
addi t2, t2, 0xC0DEC0DE

sw t2, 0(t0)

halt