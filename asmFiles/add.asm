li t0, 5 # t0 = 5
li t1, 65532 # t1 = 65532 0xFFFC

add t0, t0, t0 #t1 = 10

sw t0, 0(t1) 

halt

  org 0x0200
  halt
