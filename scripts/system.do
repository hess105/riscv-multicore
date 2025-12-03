onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /system_tb/CLK
add wave -noupdate /system_tb/nRST
add wave -noupdate -expand -group {CC MemCtrl} /system_tb/DUT/CPU/CC/dhit
add wave -noupdate -expand -group {CC MemCtrl} /system_tb/DUT/CPU/CC/state
add wave -noupdate -expand -group {CC MemCtrl} /system_tb/DUT/CPU/CC/snoop_target
add wave -noupdate -expand -group {CC MemCtrl} /system_tb/DUT/CPU/CC/next_snoop_target
add wave -noupdate -expand -group {CC MemCtrl} /system_tb/DUT/CPU/CC/cache_request
add wave -noupdate -expand -group CCIF -expand /system_tb/DUT/CPU/ccif/iwait
add wave -noupdate -expand -group CCIF /system_tb/DUT/CPU/ccif/dwait
add wave -noupdate -expand -group CCIF /system_tb/DUT/CPU/ccif/iREN
add wave -noupdate -expand -group CCIF /system_tb/DUT/CPU/ccif/dREN
add wave -noupdate -expand -group CCIF /system_tb/DUT/CPU/ccif/dWEN
add wave -noupdate -expand -group CCIF /system_tb/DUT/CPU/ccif/iload
add wave -noupdate -expand -group CCIF /system_tb/DUT/CPU/ccif/dload
add wave -noupdate -expand -group CCIF /system_tb/DUT/CPU/ccif/dstore
add wave -noupdate -expand -group CCIF /system_tb/DUT/CPU/ccif/iaddr
add wave -noupdate -expand -group CCIF /system_tb/DUT/CPU/ccif/daddr
add wave -noupdate -expand -group CCIF /system_tb/DUT/CPU/ccif/ccwait
add wave -noupdate -expand -group CCIF /system_tb/DUT/CPU/ccif/ccinv
add wave -noupdate -expand -group CCIF /system_tb/DUT/CPU/ccif/ccwrite
add wave -noupdate -expand -group CCIF -expand /system_tb/DUT/CPU/ccif/cctrans
add wave -noupdate -expand -group CCIF /system_tb/DUT/CPU/ccif/ccsnoopaddr
add wave -noupdate -expand -group CCIF /system_tb/DUT/CPU/ccif/ramWEN
add wave -noupdate -expand -group CCIF /system_tb/DUT/CPU/ccif/ramREN
add wave -noupdate -expand -group CCIF /system_tb/DUT/CPU/ccif/ramstate
add wave -noupdate -expand -group CCIF /system_tb/DUT/CPU/ccif/ramaddr
add wave -noupdate -expand -group CCIF /system_tb/DUT/CPU/ccif/ramstore
add wave -noupdate -expand -group CCIF /system_tb/DUT/CPU/ccif/ramload
add wave -noupdate -expand -group RAM /system_tb/DUT/RAM/rstate
add wave -noupdate -expand -group RAM /system_tb/DUT/RAM/halt
add wave -noupdate -expand -group RAM /system_tb/DUT/RAM/dbg_addr
add wave -noupdate -expand -group RAM /system_tb/DUT/RAM/dbg_data_out
add wave -noupdate -expand -group RAM /system_tb/DUT/RAM/mem
add wave -noupdate -divider CPU0
add wave -noupdate /system_tb/DUT/CPU/dcif0/halt
add wave -noupdate /system_tb/DUT/CPU/dcif0/ihit
add wave -noupdate /system_tb/DUT/CPU/dcif0/dhit
add wave -noupdate /system_tb/DUT/CPU/dcif0/imemaddr
add wave -noupdate /system_tb/DUT/CPU/dcif0/imemload
add wave -noupdate /system_tb/DUT/CPU/DP0/exme/instr_out
add wave -noupdate /system_tb/DUT/CPU/DP0/pcif/pc
add wave -noupdate /system_tb/DUT/CPU/DP0/pcif/next_pc
add wave -noupdate -expand -group DCACHE0 /system_tb/DUT/CPU/dcif0/datomic
add wave -noupdate -expand -group DCACHE0 /system_tb/DUT/CPU/CM0/DCACHE/link_addr
add wave -noupdate -expand -group DCACHE0 /system_tb/DUT/CPU/CM0/DCACHE/next_link_addr
add wave -noupdate -expand -group DCACHE0 /system_tb/DUT/CPU/CM0/DCACHE/link_valid
add wave -noupdate -expand -group DCACHE0 /system_tb/DUT/CPU/CM0/DCACHE/next_link_valid
add wave -noupdate -expand -group DCACHE0 /system_tb/DUT/CPU/CM0/DCACHE/dhit
add wave -noupdate -expand -group DCACHE0 /system_tb/DUT/CPU/CM0/DCACHE/state
add wave -noupdate -expand -group DCACHE0 /system_tb/DUT/CPU/CM0/DCACHE/way0
add wave -noupdate -expand -group DCACHE0 /system_tb/DUT/CPU/CM0/DCACHE/way1
add wave -noupdate -expand -group DCACHE0 /system_tb/DUT/CPU/CM0/DCACHE/daddr
add wave -noupdate -expand -group DCACHE0 /system_tb/DUT/CPU/CM0/DCACHE/daddr_l
add wave -noupdate -expand -group DCACHE0 /system_tb/DUT/CPU/CM0/DCACHE/hit_way0
add wave -noupdate -expand -group DCACHE0 /system_tb/DUT/CPU/CM0/DCACHE/hit_way1
add wave -noupdate -expand -group DCACHE0 /system_tb/DUT/CPU/CM0/DCACHE/hit_count
add wave -noupdate -expand -group DCACHE0 /system_tb/DUT/CPU/CM0/DCACHE/snoop_addr
add wave -noupdate -expand -group DCACHE0 /system_tb/DUT/CPU/CM0/DCACHE/snoop_hit_way0
add wave -noupdate -expand -group DCACHE0 /system_tb/DUT/CPU/CM0/DCACHE/snoop_hit_way1
add wave -noupdate -expand -group dcif0 /system_tb/DUT/CPU/dcif0/halt
add wave -noupdate -expand -group dcif0 /system_tb/DUT/CPU/dcif0/ihit
add wave -noupdate -expand -group dcif0 /system_tb/DUT/CPU/dcif0/imemREN
add wave -noupdate -expand -group dcif0 /system_tb/DUT/CPU/dcif0/imemload
add wave -noupdate -expand -group dcif0 /system_tb/DUT/CPU/dcif0/imemaddr
add wave -noupdate -expand -group dcif0 /system_tb/DUT/CPU/dcif0/dhit
add wave -noupdate -expand -group dcif0 /system_tb/DUT/CPU/dcif0/datomic
add wave -noupdate -expand -group dcif0 /system_tb/DUT/CPU/dcif0/dmemREN
add wave -noupdate -expand -group dcif0 /system_tb/DUT/CPU/dcif0/dmemWEN
add wave -noupdate -expand -group dcif0 /system_tb/DUT/CPU/dcif0/flushed
add wave -noupdate -expand -group dcif0 /system_tb/DUT/CPU/dcif0/dmemload
add wave -noupdate -expand -group dcif0 /system_tb/DUT/CPU/dcif0/dmemstore
add wave -noupdate -expand -group dcif0 /system_tb/DUT/CPU/dcif0/dmemaddr
add wave -noupdate /system_tb/DUT/CPU/DP0/rf/register
add wave -noupdate -group ICACHE0 /system_tb/DUT/CPU/CM0/ICACHE/current_state
add wave -noupdate -group ICACHE0 /system_tb/DUT/CPU/CM0/ICACHE/cache_mem
add wave -noupdate -group ICACHE0 /system_tb/DUT/CPU/CM0/ICACHE/cache_output
add wave -noupdate -group ICACHE0 /system_tb/DUT/CPU/CM0/ICACHE/addr
add wave -noupdate -group ICACHE0 /system_tb/DUT/CPU/CM0/ICACHE/index
add wave -noupdate -group ICACHE0 /system_tb/DUT/CPU/CM0/ICACHE/tag
add wave -noupdate -group ICACHE0 /system_tb/DUT/CPU/CM0/ICACHE/bytoff
add wave -noupdate -divider CPU1
add wave -noupdate /system_tb/DUT/CPU/dcif1/halt
add wave -noupdate /system_tb/DUT/CPU/dcif1/ihit
add wave -noupdate /system_tb/DUT/CPU/dcif1/dhit
add wave -noupdate /system_tb/DUT/CPU/dcif1/imemload
add wave -noupdate /system_tb/DUT/CPU/dcif1/imemaddr
add wave -noupdate /system_tb/DUT/CPU/DP1/pcif/pc
add wave -noupdate /system_tb/DUT/CPU/DP1/pcif/next_pc
add wave -noupdate -expand -group DCACHE1 /system_tb/DUT/CPU/CM1/DCACHE/link_addr
add wave -noupdate -expand -group DCACHE1 /system_tb/DUT/CPU/CM1/DCACHE/next_link_addr
add wave -noupdate -expand -group DCACHE1 /system_tb/DUT/CPU/CM1/DCACHE/link_valid
add wave -noupdate -expand -group DCACHE1 /system_tb/DUT/CPU/CM1/DCACHE/next_link_valid
add wave -noupdate -expand -group DCACHE1 /system_tb/DUT/CPU/CM1/DCACHE/dhit
add wave -noupdate -expand -group DCACHE1 /system_tb/DUT/CPU/CM1/DCACHE/state
add wave -noupdate -expand -group DCACHE1 /system_tb/DUT/CPU/CM1/DCACHE/way0
add wave -noupdate -expand -group DCACHE1 /system_tb/DUT/CPU/CM1/DCACHE/way1
add wave -noupdate -expand -group DCACHE1 /system_tb/DUT/CPU/CM1/DCACHE/daddr
add wave -noupdate -expand -group DCACHE1 /system_tb/DUT/CPU/CM1/DCACHE/daddr_l
add wave -noupdate -expand -group DCACHE1 /system_tb/DUT/CPU/CM1/DCACHE/hit_way0
add wave -noupdate -expand -group DCACHE1 /system_tb/DUT/CPU/CM1/DCACHE/hit_way1
add wave -noupdate -expand -group DCACHE1 /system_tb/DUT/CPU/CM1/DCACHE/hit_count
add wave -noupdate -expand -group DCACHE1 /system_tb/DUT/CPU/CM1/DCACHE/snoop_addr
add wave -noupdate -expand -group DCACHE1 /system_tb/DUT/CPU/CM1/DCACHE/snoop_hit_way0
add wave -noupdate -expand -group DCACHE1 /system_tb/DUT/CPU/CM1/DCACHE/snoop_hit_way1
add wave -noupdate -expand -group dcif1 /system_tb/DUT/CPU/dcif1/halt
add wave -noupdate -expand -group dcif1 /system_tb/DUT/CPU/dcif1/ihit
add wave -noupdate -expand -group dcif1 /system_tb/DUT/CPU/dcif1/imemREN
add wave -noupdate -expand -group dcif1 /system_tb/DUT/CPU/dcif1/imemload
add wave -noupdate -expand -group dcif1 /system_tb/DUT/CPU/dcif1/imemaddr
add wave -noupdate -expand -group dcif1 /system_tb/DUT/CPU/dcif1/dhit
add wave -noupdate -expand -group dcif1 /system_tb/DUT/CPU/dcif1/datomic
add wave -noupdate -expand -group dcif1 /system_tb/DUT/CPU/dcif1/dmemREN
add wave -noupdate -expand -group dcif1 /system_tb/DUT/CPU/dcif1/dmemWEN
add wave -noupdate -expand -group dcif1 /system_tb/DUT/CPU/dcif1/flushed
add wave -noupdate -expand -group dcif1 /system_tb/DUT/CPU/dcif1/dmemload
add wave -noupdate -expand -group dcif1 /system_tb/DUT/CPU/dcif1/dmemstore
add wave -noupdate -expand -group dcif1 /system_tb/DUT/CPU/dcif1/dmemaddr
add wave -noupdate /system_tb/DUT/CPU/DP1/rf/register
add wave -noupdate -expand -group ICACHE1 /system_tb/DUT/CPU/CM1/ICACHE/current_state
add wave -noupdate -expand -group ICACHE1 /system_tb/DUT/CPU/CM1/ICACHE/cache_mem
add wave -noupdate -expand -group ICACHE1 /system_tb/DUT/CPU/CM1/ICACHE/cache_output
add wave -noupdate -expand -group ICACHE1 /system_tb/DUT/CPU/CM1/ICACHE/addr
add wave -noupdate -expand -group ICACHE1 /system_tb/DUT/CPU/CM1/ICACHE/index
add wave -noupdate -expand -group ICACHE1 /system_tb/DUT/CPU/CM1/ICACHE/tag
add wave -noupdate -expand -group ICACHE1 /system_tb/DUT/CPU/CM1/ICACHE/bytoff
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {3663947 ps} 0}
quietly wave cursor active 1
configure wave -namecolwidth 150
configure wave -valuecolwidth 100
configure wave -justifyvalue left
configure wave -signalnamewidth 1
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridoffset 0
configure wave -gridperiod 1
configure wave -griddelta 40
configure wave -timeline 0
configure wave -timelineunits ns
update
WaveRestoreZoom {3430175 ps} {4177781 ps}
