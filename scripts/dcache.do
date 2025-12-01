onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /dcache_tb/CLK
add wave -noupdate /dcache_tb/nRST
add wave -noupdate /dcache_tb/halt
add wave -noupdate /dcache_tb/test_id
add wave -noupdate /dcache_tb/test_type
add wave -noupdate -expand -group CCIF /dcache_tb/ccif/dREN
add wave -noupdate -expand -group CCIF /dcache_tb/ccif/dWEN
add wave -noupdate -expand -group CCIF /dcache_tb/ccif/dload
add wave -noupdate -expand -group CCIF /dcache_tb/ccif/dstore
add wave -noupdate -expand -group CCIF /dcache_tb/ccif/daddr
add wave -noupdate -expand -group CCIF /dcache_tb/ccif/ccwait
add wave -noupdate -expand -group CCIF /dcache_tb/ccif/ccinv
add wave -noupdate -expand -group CCIF /dcache_tb/ccif/ccwrite
add wave -noupdate -expand -group CCIF /dcache_tb/ccif/cctrans
add wave -noupdate -expand -group CCIF /dcache_tb/ccif/ccsnoopaddr
add wave -noupdate -expand -group CCIF /dcache_tb/ccif/ramWEN
add wave -noupdate -expand -group CCIF /dcache_tb/ccif/ramREN
add wave -noupdate -expand -group CCIF /dcache_tb/ccif/ramstate
add wave -noupdate -expand -group CCIF /dcache_tb/ccif/ramaddr
add wave -noupdate -expand -group CCIF /dcache_tb/ccif/ramstore
add wave -noupdate -expand -group CCIF /dcache_tb/ccif/ramload
add wave -noupdate -expand -group DCACHE0 /dcache_tb/DCACHE0/dhit
add wave -noupdate -expand -group DCACHE0 /dcache_tb/DCACHE0/state
add wave -noupdate -expand -group DCACHE0 -expand /dcache_tb/DCACHE0/way0
add wave -noupdate -expand -group DCACHE0 -expand /dcache_tb/DCACHE0/way1
add wave -noupdate -expand -group DCACHE0 /dcache_tb/DCACHE0/daddr
add wave -noupdate -expand -group DCACHE0 /dcache_tb/DCACHE0/hit_way0
add wave -noupdate -expand -group DCACHE0 /dcache_tb/DCACHE0/hit_way1
add wave -noupdate -expand -group DCACHE0 /dcache_tb/DCACHE0/hit_count
add wave -noupdate -expand -group DCACHE0 /dcache_tb/DCACHE0/snoop_addr
add wave -noupdate -expand -group DCACHE0 /dcache_tb/DCACHE0/snoop_hit_way0
add wave -noupdate -expand -group DCACHE0 /dcache_tb/DCACHE0/snoop_hit_way1
add wave -noupdate -expand -group DCACHE1 /dcache_tb/DCACHE1/dhit
add wave -noupdate -expand -group DCACHE1 /dcache_tb/DCACHE1/state
add wave -noupdate -expand -group DCACHE1 -expand /dcache_tb/DCACHE1/way0
add wave -noupdate -expand -group DCACHE1 -expand /dcache_tb/DCACHE1/way1
add wave -noupdate -expand -group DCACHE1 /dcache_tb/DCACHE1/daddr
add wave -noupdate -expand -group DCACHE1 /dcache_tb/DCACHE1/hit_way0
add wave -noupdate -expand -group DCACHE1 /dcache_tb/DCACHE1/hit_way1
add wave -noupdate -expand -group DCACHE1 /dcache_tb/DCACHE1/hit_count
add wave -noupdate -expand -group DCACHE1 /dcache_tb/DCACHE1/snoop_addr
add wave -noupdate -expand -group DCACHE1 /dcache_tb/DCACHE1/snoop_hit_way0
add wave -noupdate -expand -group DCACHE1 /dcache_tb/DCACHE1/snoop_hit_way1
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {1370986 ps} 0}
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
WaveRestoreZoom {1330040 ps} {1419472 ps}
