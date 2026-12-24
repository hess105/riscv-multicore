# The sc.w result must reach an instruction that uses it immediately.
  org 0x0000
  ori   x10, x0, 0x400
  ori   x11, x0, 5
  lr.w  x5,  (x10)
  sc.w  x6,  x11, (x10)      # succeeds: x6 = 0
  addi  x7,  x6, 100         # 100
  sw    x7,  4(x10)
  sc.w  x6,  x10, (x10)      # no reservation: x6 = 1, no store
  addi  x8,  x6, 200         # 201
  sw    x8,  8(x10)
  sc.w  x9,  x10, 64(x0)     # sc.w that misses, no reservation: must not store
  sw    x9,  12(x10)
  halt

  org 0x0200
  halt
