# Jump and Link Returnable
org 0x0000
li t5, 65532 # FFFC
li t6, 65528 # FFF8
li t4, target

jalr t4

li t1, 2
sw t1, 0(t6)

halt

target:

li t0, 1
sw t0, 0(t5)

ret

halt
