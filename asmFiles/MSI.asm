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

// CORE1
org 0x0200