## STRUCTURAL HAZRAD
## 

org   0x0000
lw    x11, 0($4)
addi x5, x0, 5
addi x12, x0, 10
addi x13, x0, 10


sw $12,4($10) 

nop
nop
nop
nop
nop

halt

org   0x0F00
cfw   0x7337
cfw   0x2701
cfw   0x1337