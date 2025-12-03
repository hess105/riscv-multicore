# Halt Test?
org 0x0000
li t5, 65532

li t0, 1
sw t0, 0(t5)

halt

li t0, 2
sw t0, 0(t5)

halt

  org 0x0200
  halt