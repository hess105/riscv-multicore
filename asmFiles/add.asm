li t0, 5 # t0 = 5
li t1, 65532 # t1 = 65532 0xFFFC
nop 
nop 
nop

add t0, t0, t0 #t1 = 10
nop 
nop
nop

sw t0, 0(t1) 

halt
