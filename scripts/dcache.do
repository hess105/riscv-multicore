onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate -expand -group Global /dcache_tb/CLK
add wave -noupdate -expand -group Global /dcache_tb/nRST
add wave -noupdate -expand -group Global /dcache_tb/test_id
add wave -noupdate -expand -group Global /dcache_tb/ihit
add wave -noupdate -expand -group DUT /dcache_tb/DUT/daddr
add wave -noupdate -expand -group DUT /dcache_tb/DUT/state
add wave -noupdate -expand -group DUT -expand /dcache_tb/DUT/way0
add wave -noupdate -expand -group DUT -expand /dcache_tb/DUT/way1
add wave -noupdate -expand -group DUT /dcache_tb/DUT/dhit
add wave -noupdate -expand -group DUT /dcache_tb/DUT/hit_count
add wave -noupdate -expand -group DCIF /dcache_tb/dcif/dhit
add wave -noupdate -expand -group DCIF /dcache_tb/dcif/datomic
add wave -noupdate -expand -group DCIF /dcache_tb/dcif/dmemREN
add wave -noupdate -expand -group DCIF /dcache_tb/dcif/dmemWEN
add wave -noupdate -expand -group DCIF /dcache_tb/dcif/dmemload
add wave -noupdate -expand -group DCIF /dcache_tb/dcif/dmemstore
add wave -noupdate -expand -group DCIF /dcache_tb/dcif/dmemaddr
add wave -noupdate -expand -group CIF0 /dcache_tb/cif0/dwait
add wave -noupdate -expand -group CIF0 /dcache_tb/cif0/dREN
add wave -noupdate -expand -group CIF0 /dcache_tb/cif0/dWEN
add wave -noupdate -expand -group CIF0 /dcache_tb/cif0/dload
add wave -noupdate -expand -group CIF0 /dcache_tb/cif0/dstore
add wave -noupdate -expand -group CIF0 /dcache_tb/cif0/daddr
add wave -noupdate -expand -group CIF0 /dcache_tb/cif0/ccwait
add wave -noupdate -expand -group CIF0 /dcache_tb/cif0/ccinv
add wave -noupdate -expand -group CIF0 /dcache_tb/cif0/ccwrite
add wave -noupdate -expand -group CIF0 /dcache_tb/cif0/cctrans
add wave -noupdate -expand -group CIF0 /dcache_tb/cif0/ccsnoopaddr
add wave -noupdate -expand -group RAM /dcache_tb/RAM/rstate
add wave -noupdate -expand -group RAM /dcache_tb/RAM/addr
add wave -noupdate -expand -group RAM /dcache_tb/RAM/dbg_addr
add wave -noupdate -expand -group RAM /dcache_tb/RAM/dbg_data_out
add wave -noupdate -expand -group RAM /dcache_tb/RAM/q
add wave -noupdate -expand -group RAM /dcache_tb/RAM/mem
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {266 ns} 0}
quietly wave cursor active 1
configure wave -namecolwidth 150
configure wave -valuecolwidth 213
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
WaveRestoreZoom {219 ns} {322 ns}
