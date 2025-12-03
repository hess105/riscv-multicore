#----------------------------------------------------------
# Parallel Algorithm (Lab 12)
# Written by Jeffrey Hess
#----------------------------------------------------------

#----------------------------------------------------------
# Core 1 - Producer
#----------------------------------------------------------
  org   0x0000 
  li    sp, 0xFFFC                  # core 1 stack
  jal   mainc1                      # core 1 main program

  

  halt

mainc1:
  push  ra                          # save return address to local stack
  
  ori   t0, x0, seed                # pull initial seed address
  lw    a2, 0(t0)                   # load the value stored at address

  addi  s2, x0, 0                   # initalize counter variable to 0
  addi  s3, x0, 256                 # initialize counter exit condition
  ori   s4, x0, g_stack_base        # pull base stack address
  ori   s5, x0, g_stack_count       # pull count stack address

crcloop:

  jal   crc32                       # do crc32 subroutine, input into a2 already provided
  
  or    a2, x0, a0                  # load a2 with result from crc (This is the new seed)
  
  # a0 now has crc32 output, we need to store to global stack
    
push_attempt:
  # lrw the stack count
  lr.w  t2, (s5)                   # Load stack count (t2) reservedly
  
  # Calculate new stack state
  addi  t2, t2, 1                   # New count = count + 1
  slli  t3, t2, 2                   # Multiply height by 4 to find offset
  add   t3, s4, t3                  # Add base and offset to find new address
  
  # Store the CRC output
  sw    a0, 0(t3)                   # Store the CRC value (a0) into the stack

  # scw the new stack count
  sc.w  t6, t2, (s5)               # Try to store new count (t2) atomically
  bne   t6, x0, push_attempt        # If SC failed (t6 != 0), retry

  # exit condition
  addi  s2, s2, 1                   # increment counter by 1          
  bne   s2, s3, crcloop             # check for the loop being finished

  pop   ra                          # get return address
  ret

#----------------------------------------------------------
# Shared Functions
#----------------------------------------------------------
# pass in an address to lock function in argument register 0
# returns when lock is available
lock:
acquire:
  lr.w    t0, (a0)                  # load lock location
  bne     t0, zero, acquire         # wait on lock to be open
  li      t1, 1
  sc.w    t2, t1, (a0)
  bne     t2, zero, lock            # if sc.w failed, retry (In case of SC failure, rd gets written 1 (!= 0))
  ret

# pass in an address to unlock function in argument register 0
# returns after freeing lock
unlock:
  sw      zero, 0(a0)               # exclusive writer safe to clear the lock
  ret

# crc functionality, we just need to call crc after givng a2 the n-1 value needed, it should return automatically with jal
crc32:
  lui $t1, 0x04C11
  ori $t1, $t1, 0x7B7
  addi $t1, $t1, 0x600
  or $t2, $0, $0
  ori $t3, $0, 32
  
l1:
  slt $t4, $t2, $t3
  beq $t4, $0, l2
  
  ori $t5, $0, 31
  srl $t4, $a2, $t5
  ori $t5, $0, 1
  sll $a2,$a2,$t5
  beq $t4, $0, l3
  xor $a2, $a2, $t1
l3:
  addi $t2, $t2, 1
  j l1
l2:
  or $a0, $a2, $0
  jr $1

# max functionality (a2=a,a3=b) returns a0=max(a,b)--------------
max:
  push  $1
  or    $a0, $0, $a2
  slt   $t0, $a2, $a3
  beq   $t0, $0, maxrtn
  or    $a0, $0, $a3
maxrtn:
  pop   $1
  jr    $1
  #--------------------------------------------------

  # min functionality (a2=a,a3=b) returns a0=min(a,b)--------------
min:
  push  $1
  or    $a0, $0, $a2
  sltu  $t0, $a3, $a2 # changes from slt to sltu
  beq   $t0, $0, minrtn
  or    $a0, $0, $a3
minrtn:
  pop   $1
  jr    $1
  #--------------------------------------------------

#----------------------------------------------------------
# Core 2 - Consumer
#----------------------------------------------------------
  org   0x0200                  
  li    sp, 0x7FFC                  # core 2 stack
  jal   mainc2                      # core 2 main program
  halt

mainc2:
  push  ra                          # save return address

  ori   s2, x0, 0                   # initalize sum
  ori   s3, x0, 0                   # initialize max
  ori   s4, x0, 0xFFFF              # initialize min
  addi  s5, x0, -1                  # initalize check for seeing if stack count is -1

  ori   s6, x0, g_stack_count       # pull the count stack address
  ori   s7, x0, g_stack_base        # pull the base stack address

  # only exit if we do all 256 operations...
  ori   s8, x0, 0                   # initalize finished counter
  ori   s9, x0, 256                 # initalize finished limit

  # ----------------------- #
  # Main computations:

check_stack:

# atomic pop attempt using LR/SC for g_stack_count
pop_attempt:
  # lrw the stack count
  lr.w  t1, (s6)                   # Load stack count (t1) reservedly
  
  # Check if stack is empty (t1 == -1)
  beq   t1, s5, stack_empty         # If t1 == -1, stack is truly empty, break LR/SC loop
  
  # Calculate stack state before decrement
  slli  t2, t1, 2                   # Height * 4 (word offset)
  add   t3, s7, t2                  # Calculate top element address

  # Perform pop operations (read, zero out, decrement count) from manual
  lw    a2, 0(t3)                   # load info from top of stack into a2
  
  sw    x0, 0(t3)                   # load 0 into used location
  addi  t1, t1, -1                  # subtract 1 from height (t1 is the new count value)

  # scw the new stack count
  sc.w  t6, t1, (s6)               # Try to store new count (t1) atomically
  bne   t6, x0, pop_attempt         # If SC failed (t6 != 0), retry
  
  j     pop_succeeded               # If SC succeeded, continue processing

stack_empty:
  # Stack is empty, check exit condition
  bne   s8, s9, check_stack         # return to check_stack
  
  j     finished

pop_succeeded:

  # Mask the  value to the lower 16 bits
  slli  a2, a2, 16
  srli  a2, a2, 16

  # perform max calculation
  or    a3, x0, s3                  # load previous max into a3
  jal   max
  or    s3, x0, a0                  # store new max

  # perform min operation
  or    a3, x0, s4                  # load previous min into a3
  jal   min
  or    s4, x0, a0                  # store new min

  # perform average operation
  add   s2, s2, a2                  # add a2 to s2 for running count to be processed in finish state

  addi  s8, s8, 1                   # increment the checker
  
  j     check_stack                 # return to check stack

  # ----------------------- #
finished: 

  # attempt to get lock to check if we can do anything
  ori   a0, zero, lock_var          # move lock to argument register
  jal   lock                        # try to acquire the lock

  # store our max
  ori   t0, x0, max_ret
  sw    s3, 0(t0)

  # store our min
  ori   t0, x0, min_ret
  sw    s4, 0(t0)

  # compute average
  ori   t1, x0, 0
  srli  t1, s2, 8
  # store our average
  ori   t0, x0, avg_ret
  sw    t1, 0(t0)

  # release the lock
  ori   a0, zero, lock_var          # move lock to argument register
  jal   unlock                      # release the lock
  pop   ra                          # get return address
  ret

#----------------------------------------------------------
# Shared Data Segment
#----------------------------------------------------------
org 0x0300
seed:
  cfw 0xDEADBEEF                    # initalize the seed value
lock_var:
  cfw 0x00000000                    # lock starts unlocked, should end unlocked
max_ret:
  cfw 0xE0E0E0E0
min_ret:
  cfw 0xE0E0E0E0
avg_ret:
  cfw 0xE0E0E0E0
g_stack_count:
  cfw 0xFFFFFFFF                    # initalize to -1 to know when stack is truly empty
g_stack_base:
  cfw 0x00000000
