# Jump and Link

org 0x0000
li t5, 65532

jal target  # jump to target and save position to ra

li t0, 2 # not taken
sw t0, 0(t5)

halt

target:

li t0, 1 # taken
sw t0, 0(t5)

halt

  org 0x0200
  halt
