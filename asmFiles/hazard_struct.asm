## STRUCTURAL HAZRAD
## Using the same part in two different instructions at the same time

org   0x0000

li $4, 0xf00
lw    x11, 0($4)
addi x5, x11, 5
addi x10, x0, 400


sw $5,4($10) 

halt

org   0x0F00
cfw   0x7337
cfw   0x2701
cfw   0x1337

  org 0x0200
  halt
