# A branch / jalr that depends on the load right before it must use the loaded value.
  org 0x0000
  ori   x10, x0, 0x400
  ori   x6,  x0, 7
  ori   x20, x0, 1
  lw    x5,  0(x10)          # x5 = 7
  bne   x5,  x6, fail        # not taken
  lw    x7,  4(x10)          # x7 = address of "ok"
  jalr  x0,  x7, 0
fail:
  ori   x20, x0, 0xBAD
ok:
  sw    x20, 8(x10)
  halt

  org 0x0200
  halt

  org 0x0400
  cfw 7
  cfw ok
  cfw 0
