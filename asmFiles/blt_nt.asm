# BLT
# Branch Less Then
# NOT TAKEN

org 0x0000
li t5, 65532

li t0, 0
li t1, 5
li t2, -3

blt t1, t2, pass # if t0 < t1 then target
# This case we do not pass this case
# Thus 0(0xFFFC) = 2

li t0, 2
sw t0, 0(t5)

halt

pass:

li t0, 1
sw t0, 0(t5)

halt

  org 0x0200
  halt
