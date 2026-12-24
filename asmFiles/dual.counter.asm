# Both cores add 1 to a shared counter 50 times under an lr/sc lock.
# Core 1 keeps running after core 0 halts, so core 0's dirty lines must stay visible.
  org 0x0000
  jal   work
  halt

  org 0x0200
  jal   work
  ori   x12, x0, 0           # linger, then read data core 0 last wrote
  ori   x13, x0, 200
delay:
  addi  x12, x12, 1
  bne   x12, x13, delay
  sw    x14, 0x410(x0)
  halt

work:
  ori   x10, x0, 0x400       # lock
  ori   x20, x0, 0
  ori   x21, x0, 50
again:
  lr.w  x5,  (x10)
  bne   x5,  x0, again
  ori   x6,  x0, 1
  sc.w  x7,  x6, (x10)
  bne   x7,  x0, again
  lw    x8,  0x408(x0)       # counter, different block from the lock
  addi  x8,  x8, 1
  sw    x8,  0x408(x0)
  sw    x8,  0x40c(x0)
  sw    x0,  0(x10)          # unlock
  addi  x20, x20, 1
  bne   x20, x21, again
  ret

  org 0x0400
  cfw 0
  cfw 0
  cfw 0
  cfw 0
  cfw 0
