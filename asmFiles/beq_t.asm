# BEQ
# Branch Equal To
# TAKEN

org 0x0000
li t5, 65532

li t0, 0
li t1, 10
li t2, 10

beq t1, t2, pass # if t1 == t2 then pass
# Should return true and thus (t0 = 1)
# (0xFFFC) = 1

li t0, 2
sw t0, 0(t5)

halt

pass:

li t0, 1
sw t0, 0(t5)

halt

  org 0x0200
  halt
