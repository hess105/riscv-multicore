## RAW DATA HAZRAD
## fails due to x5 not having the right data when read

addi x5, x0, 5 #x12 = 5
addi x12, x5, 10

sw $12,4($10) 

nop
nop
nop
nop
nop

halt
