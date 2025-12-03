// This program is the unit test for control hazards

// Control hazards are when a branch should be taken, but additional instructions take place before the transition occurs

org   0x0000

addi x1, x0, 5
addi x2, x0, 5
addi x3, x0, 1

// Avoid other hazards
nop
nop

beq x1, x2, taken

addi x3, x0, -2

taken:

addi x6, x0, 1

addi x9, x0, 0xFFF4

// Avoid other hazards
nop
nop

sw x3, 0(x9)
sw x6, 4(x9)



halt

  org 0x0200
  halt