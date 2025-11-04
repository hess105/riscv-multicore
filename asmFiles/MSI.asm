// Generic Idea

// ##########################################################
// Key Transitions Explained
// ##########################################################
// I → S  : Core reads, no peer has modified copy
// I → M  : Core writes, must own the line (BusRdX)
// S → M  : Core writes, peers must invalidate (BusRdX)
// M → S  : Peer reads, requires write-back
// M → I  : Peer writes, write-back then invalidate
// S → I  : Peer writes, silent invalidate
// M → M  : Silent hit (no bus)
// S → S  : Silent shared read

// CORE0
org 0x0000


// CORE1
org 0x0200