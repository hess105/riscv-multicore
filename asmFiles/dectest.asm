#========================================
# RISC-V Debug Harness for Mergesort CPU
#   - Hazard microtests
#   - Small merge() test
# Core 0 entry: 0x0000
#========================================

#----------------------------------------
# Core 0: run tests in sequence
#----------------------------------------
org 0x0000

  # Run ALU->branch hazard test
  jal   x1, test_addi_beq

  # Run lw->sw hazard test
  jal   x1, test_lw_sw

  # Run lw->beq hazard test
  jal   x1, test_lw_beq

  # Run small merge() test
  jal   x1, test_merge_small

  halt


#========================================
# Test 1: ADDI then BEQ (ALU -> branch)
#  - Pattern similar to merge tail loops:
#      addi x13, x13, -1
#      beq  x13, x0, done
#  - We loop x5 from 3 down to 0 and store it.
#  - Expected result: res_addi_beq = 0
#========================================
test_addi_beq:
  ori   x5, x0, 3       # x5 = 3

t1_loop:
  addi  x5, x5, -1      # x5--
  beq   x5, x0, t1_done # should exit when x5 == 0
  jal   x0, t1_loop

t1_done:
  ori   x10, x0, res_addi_beq
  sw    x5, 0(x10)      # store final x5
  jr    x1              # return


#========================================
# Test 2: LW then SW (load-use into store)
#  - Classic load->use hazard:
#      lw x5, 0(x10)
#      sw x5, 0(x11)
#  - Expected: dst_lw_sw == val_lw_sw
#========================================
test_lw_sw:
  ori   x10, x0, val_lw_sw
  ori   x11, x0, dst_lw_sw

  lw    x5, 0(x10)      # load value
  sw    x5, 0(x11)      # immediately store it

  jr    x1


#========================================
# Test 3: LW then BEQ (load-use into branch)
#  - Pattern:
#      lw  x5, 0(x10)
#      beq x5, x0, wrong
#  - val_lw_beq = 1, so branch should NOT be taken.
#  - Expected: res_lw_beq = 1
#========================================
test_lw_beq:
  ori   x10, x0, val_lw_beq
  lw    x5, 0(x10)

  beq   x5, x0, t3_wrong

  # Correct path (x5 != 0)
  ori   x11, x0, res_lw_beq
  sw    x5, 0(x11)
  jr    x1

t3_wrong:
  # If we branch here, hazard is broken:
  ori   x11, x0, res_lw_beq
  sw    x5, 0(x11)      # will store 0 if wrong
  jr    x1


#========================================
# Test 4: Small merge() test
#
# Uses your merge function with:
#   L = [1, 4, 7]
#   R = [2, 3, 6]
# Expect:
#   merge_dst = [1,2,3,4,6,7]
#
# merge signature (from your code):
#   x12 = ptr to list 1
#   x13 = size of list 1 (elements)
#   x14 = ptr to list 2
#   x15 = size of list 2 (elements)
#   dst is at [sp] (merge does: lw x5, 0(x2))
#========================================
test_merge_small:
  # Set up a simple stack with dst pointer at [sp]
  ori   x2,  x0, stack_space   # sp = &stack_space
  ori   x5,  x0, merge_dst     # x5 = &merge_dst[0]
  sw    x5,  0(x2)             # [sp] = dst pointer

  # Case 1: L1 and R1 (3 elements each)
  ori   x12, x0, L1            # ptr to left array
  ori   x13, x0, 3             # len(left)
  ori   x14, x0, R1            # ptr to right array
  ori   x15, x0, 3             # len(right)

  jal   x1, merge              # call your merge()

  # After this, merge_dst should contain: 1,2,3,4,6,7
  jr    x1


#========================================
# Your merge() function (unchanged)
# (single-core test, so no flag/coherence issues)
#========================================
# void merge(int* x12, int x13, int* x14, int x15, int* dst=[sp])
#   x12 : pointer to list 1
#   x13 : size of list 1 (elements)
#   x14 : pointer to list 2
#   x15 : size of list 2 (elements)
#   dst : [x2] = pointer to merged list location
#----------------------------------------
merge:
  lw    x5, 0(x2)        # dst = [sp]

m_1:
  bne   x13, x0, m_3

m_2:
  bne   x15, x0, m_3
  j     m_end

m_3:
  beq   x15, x0, m_4     # if len2 == 0 -> copy left
  beq   x13, x0, m_5     # if len1 == 0 -> copy right

  lw    x6, 0(x12)       # left[0]
  lw    x7, 0(x14)       # right[0]
  slt   x4, x6, x7       # x4 = (left < right)?
  beq   x4, x0, m_3a     # if left >= right, go pick right

  # pick from left
  sw    x6, 0(x5)
  addi  x5, x5, 4        # dst++
  addi  x12, x12, 4      # left++
  addi  x13, x13, -1     # len1--
  j     m_1

m_3a:
  # pick from right
  sw    x7, 0(x5)
  addi  x5, x5, 4        # dst++
  addi  x14, x14, 4      # right++
  addi  x15, x15, -1     # len2--
  j     m_1

m_4:  # copy remaining left
  lw    x6, 0(x12)
  sw    x6, 0(x5)
  addi  x5, x5, 4
  addi  x13, x13, -1
  addi  x12, x12, 4
  beq   x13, x0, m_end
  j     m_4

m_5:  # copy remaining right
  lw    x7, 0(x14)
  sw    x7, 0(x5)
  addi  x5, x5, 4
  addi  x15, x15, -1
  addi  x14, x14, 4
  beq   x15, x0, m_end
  j     m_5

m_end:
  jr    x1


#========================================
# Data Region
#========================================
org 0x0400

#----- Test 1 result -----
res_addi_beq:
  cfw 0xDEADBEEF      # overwritten by test1 (expected: 0)

#----- Test 2 data -----
val_lw_sw:
  cfw 0x12345678      # source value
dst_lw_sw:
  cfw 0x00000000      # should become 0x12345678

#----- Test 3 data -----
val_lw_beq:
  cfw 1               # non-zero so branch shouldn't be taken
res_lw_beq:
  cfw 0xDEADBEEF      # expected: 1

#----- Test 4: Merge arrays -----
# L1 = [1, 4, 7]
L1:
  cfw 1
  cfw 4
  cfw 7

# R1 = [2, 3, 6]
R1:
  cfw 2
  cfw 3
  cfw 6

# Output buffer for merge result (6 elements)
merge_dst:
  cfw 0
  cfw 0
  cfw 0
  cfw 0
  cfw 0
  cfw 0

# Stack space for passing dst pointer
stack_space:
  cfw 0
