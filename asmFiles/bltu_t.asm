# BLTU
# Branch Less Then Unsigned
# NOT TAKEN

org 0x0000
li t5, 65532

li t0, 0
li t1, 5
li t2, 10

bltu t1, t2, pass

li t0, 2
sw t0, 0(t5)

halt

pass:

li t0, 1
sw t0, 0(t5)

halt

  org 0x0200
  halt
