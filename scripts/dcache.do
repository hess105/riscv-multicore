onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /system_tb/CLK
add wave -noupdate /system_tb/nRST
add wave -noupdate -expand -group CCIF /system_tb/DUT/CPU/CC/ccif/iwait
add wave -noupdate -expand -group CCIF /system_tb/DUT/CPU/CC/ccif/dwait
add wave -noupdate -expand -group CCIF /system_tb/DUT/CPU/CC/ccif/iREN
add wave -noupdate -expand -group CCIF /system_tb/DUT/CPU/CC/ccif/dREN
add wave -noupdate -expand -group CCIF /system_tb/DUT/CPU/CC/ccif/dWEN
add wave -noupdate -expand -group CCIF /system_tb/DUT/CPU/CC/ccif/iload
add wave -noupdate -expand -group CCIF /system_tb/DUT/CPU/CC/ccif/dload
add wave -noupdate -expand -group CCIF /system_tb/DUT/CPU/CC/ccif/dstore
add wave -noupdate -expand -group CCIF /system_tb/DUT/CPU/CC/ccif/iaddr
add wave -noupdate -expand -group CCIF /system_tb/DUT/CPU/CC/ccif/daddr
add wave -noupdate -expand -group CCIF /system_tb/DUT/CPU/CC/ccif/ramWEN
add wave -noupdate -expand -group CCIF /system_tb/DUT/CPU/CC/ccif/ramREN
add wave -noupdate -expand -group CCIF /system_tb/DUT/CPU/CC/ccif/ramstate
add wave -noupdate -expand -group CCIF /system_tb/DUT/CPU/CC/ccif/ramaddr
add wave -noupdate -expand -group CCIF /system_tb/DUT/CPU/CC/ccif/ramstore
add wave -noupdate -expand -group CCIF /system_tb/DUT/CPU/CC/ccif/ramload
add wave -noupdate -expand -group {CC (Mem Ctrl)} /system_tb/DUT/CPU/CC/dhit
add wave -noupdate -expand -group {CC (Mem Ctrl)} /system_tb/DUT/CPU/CC/state
add wave -noupdate -expand -group {CC (Mem Ctrl)} /system_tb/DUT/CPU/CC/next_state
add wave -noupdate -expand -group {CC (Mem Ctrl)} /system_tb/DUT/CPU/CC/snoop_target
add wave -noupdate -expand -group {CC (Mem Ctrl)} /system_tb/DUT/CPU/CC/next_snoop_target
add wave -noupdate -expand -group {CC (Mem Ctrl)} /system_tb/DUT/CPU/CC/cache_request
add wave -noupdate -divider CPU0
add wave -noupdate /system_tb/DUT/CPU/DP0/pcif/pc
add wave -noupdate /system_tb/DUT/CPU/DP0/pcif/next_pc
add wave -noupdate -expand -group DCACHE0 /system_tb/DUT/CPU/CM0/DCACHE/ihit
add wave -noupdate -expand -group DCACHE0 /system_tb/DUT/CPU/CM0/DCACHE/dhit
add wave -noupdate -expand -group DCACHE0 /system_tb/DUT/CPU/CM0/DCACHE/state
add wave -noupdate -expand -group DCACHE0 /system_tb/DUT/CPU/CM0/DCACHE/way0
add wave -noupdate -expand -group DCACHE0 /system_tb/DUT/CPU/CM0/DCACHE/way1
add wave -noupdate -expand -group DCACHE0 /system_tb/DUT/CPU/CM0/DCACHE/daddr
add wave -noupdate -expand -group DCACHE0 /system_tb/DUT/CPU/CM0/DCACHE/hit_count
add wave -noupdate -expand -group DCACHE0 /system_tb/DUT/CPU/CM0/DCACHE/snoop_addr
add wave -noupdate -expand -group DCACHE0 /system_tb/DUT/CPU/CM0/DCACHE/snoop_hit_way0
add wave -noupdate -expand -group DCACHE0 /system_tb/DUT/CPU/CM0/DCACHE/snoop_hit_way1
add wave -noupdate -expand -group ICACHE0 /system_tb/DUT/CPU/CM0/ICACHE/current_state
add wave -noupdate -expand -group ICACHE0 /system_tb/DUT/CPU/CM0/ICACHE/cache_mem
add wave -noupdate -expand -group ICACHE0 /system_tb/DUT/CPU/CM0/ICACHE/cache_output
add wave -noupdate -expand -group ICACHE0 /system_tb/DUT/CPU/CM0/ICACHE/addr
add wave -noupdate -expand -group ICACHE0 /system_tb/DUT/CPU/CM0/ICACHE/index
add wave -noupdate -expand -group ICACHE0 /system_tb/DUT/CPU/CM0/ICACHE/tag
add wave -noupdate -expand -group ICACHE0 /system_tb/DUT/CPU/CM0/ICACHE/bytoff
add wave -noupdate -divider CPU1
add wave -noupdate /system_tb/DUT/CPU/DP1/pcif/pc
add wave -noupdate /system_tb/DUT/CPU/DP1/pcif/next_pc
add wave -noupdate -expand -group DCACHE1 /system_tb/DUT/CPU/CM1/DCACHE/ihit
add wave -noupdate -expand -group DCACHE1 /system_tb/DUT/CPU/CM1/DCACHE/dhit
add wave -noupdate -expand -group DCACHE1 /system_tb/DUT/CPU/CM1/DCACHE/state
add wave -noupdate -expand -group DCACHE1 /system_tb/DUT/CPU/CM1/DCACHE/way0
add wave -noupdate -expand -group DCACHE1 /system_tb/DUT/CPU/CM1/DCACHE/way1
add wave -noupdate -expand -group DCACHE1 /system_tb/DUT/CPU/CM1/DCACHE/daddr
add wave -noupdate -expand -group DCACHE1 /system_tb/DUT/CPU/CM1/DCACHE/hit_way0
add wave -noupdate -expand -group DCACHE1 /system_tb/DUT/CPU/CM1/DCACHE/hit_way1
add wave -noupdate -expand -group DCACHE1 /system_tb/DUT/CPU/CM1/DCACHE/hit_count
add wave -noupdate -expand -group DCACHE1 /system_tb/DUT/CPU/CM1/DCACHE/snoop_addr
add wave -noupdate -expand -group DCACHE1 /system_tb/DUT/CPU/CM1/DCACHE/snoop_hit_way0
add wave -noupdate -expand -group DCACHE1 /system_tb/DUT/CPU/CM1/DCACHE/snoop_hit_way1
add wave -noupdate -expand -group ICACHE1 /system_tb/DUT/CPU/CM1/ICACHE/current_state
add wave -noupdate -expand -group ICACHE1 /system_tb/DUT/CPU/CM1/ICACHE/cache_mem
add wave -noupdate -expand -group ICACHE1 /system_tb/DUT/CPU/CM1/ICACHE/cache_output
add wave -noupdate -expand -group ICACHE1 /system_tb/DUT/CPU/CM1/ICACHE/addr
add wave -noupdate -expand -group ICACHE1 /system_tb/DUT/CPU/CM1/ICACHE/index
add wave -noupdate -expand -group ICACHE1 /system_tb/DUT/CPU/CM1/ICACHE/tag
add wave -noupdate -expand -group ICACHE1 /system_tb/DUT/CPU/CM1/ICACHE/bytoff
add wave -noupdate -expand -group RAM /system_tb/DUT/RAM/rstate
add wave -noupdate -expand -group RAM /system_tb/DUT/RAM/halt
add wave -noupdate -expand -group RAM /system_tb/DUT/RAM/dbg_addr
add wave -noupdate -expand -group RAM /system_tb/DUT/RAM/dbg_data_out
add wave -noupdate -expand -group RAM /system_tb/DUT/RAM/mem
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {1301104 ps} 0}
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
WaveRestoreZoom {1287571 ps} {1645295 ps}
