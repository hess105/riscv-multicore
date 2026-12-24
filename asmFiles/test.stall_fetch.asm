# Instructions following a load must survive a data miss that overlaps an instruction miss.
  org 0x0000
  ori   x10, x0, 0x400
  ori   x20, x0, 0
  lw    x5,  0(x10)
  addi  x20, x20, 1
  addi  x20, x20, 2
  addi  x20, x20, 4
  lw    x6,  64(x10)
  addi  x20, x20, 8
  addi  x20, x20, 16
  addi  x20, x20, 32
  sw    x20, 128(x10)
  addi  x20, x20, 64
  addi  x20, x20, 128
  sw    x20, 4(x10)
  halt

  org 0x0200
  halt
