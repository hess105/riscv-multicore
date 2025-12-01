// Generic Idea

// M to M - Step 6
// M to S - Step 4
// M to I - Step
// S to M - Step 3, 5
// S to S - Step
// S to I - Step 3, 5, 8
// I to M - Step 1
// I to S - Step 2, 4, 7
// I to I - Step

// Steps

// 1 -
// Core0 writes to address A - I to M
// Core1

// 2 -
// Core0
// Core1 loads from address A - I to S

// 3 -
// Core0 snoops - S to I
// Core1 writes to address A - S to M

// 4 -
// Core0 loads from address A - I to S
// Core1 snoops - M to S

// 5 -
// Core0 writes to address A - S to M
// Core1 snoops - S to I

// 6 -
// Core0 writes to address A - M to M
// Core1

// 7 - 
// Core0 snoops - M to S
// Core1 reads from address A - I to S

// 8 -
// Core0 snoops - S to I
// Core1 writes to address A - S to M

// CORE0
org 0x0000

// JEFFF ADD MORE NOPS TO ALL OF THEM BEFORE SUBMISSION!!!!!
// READ ME!zzzz

// Invalid to Modified
ori t0, x0, 0x0300 // mem address
ori t1, x0, 0xDEADBEEF // mem data
sw t1, 0(t0) // store t1 -> 0xFFFC
nop
nop
nop
nop
// Modified to Share by CORE1

// wait for core1

// Shared to Modified
ori t2, x0, 0xC0FFEE00 // mem data
nop
nop
nop
nop
sw t2, 0(t0) // overwrite deadbeef
nop
nop
nop
nop
nop
nop
nop
nop
// Modified to Invalid by Core1


// Invalid to Invalid

nop
nop
nop
nop
nop
nop
nop
nop
// Invalid to shared
lw t3, 0(t0) // load deadbeef

// Shared to Shared

halt


// ######
// CORE1
org 0x0200

// Invalid to Modified
ori t0, x0, 0x0300 // mem address
ori t1, x0, 0x0000 // mem data
// wait for core1
nop
nop
nop
nop
// Invalid to shared
lw t1, 0(t0) // load 0xDEADBEEF to t1

ori t2, x0, 0xC0FFEE01 // mem data
nop
nop
nop
nop
// Shared to Invalid by Core0
// wait fore core0

// Invalid to Modified
nop
nop
nop
nop
nop
nop
nop
nop
sw t2, 0(t0)
// Modified to Modified
sw t1, 0(t0)
nop
nop
nop
nop
// Modified to Shared by core0
nop
nop
nop
nop
nop
nop
nop
nop
// Shared to Shared
lw t3, 0(t0)

halt
