onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /dcache_tb/CLK
add wave -noupdate /dcache_tb/nRST
add wave -noupdate /dcache_tb/DUT/state
add wave -noupdate /dcache_tb/DUT/hit_count
add wave -noupdate /dcache_tb/DUT/next_last_recently_used
add wave -noupdate -expand -group Caches /dcache_tb/DUT/daddr
add wave -noupdate -expand -group Caches /dcache_tb/DUT/way0_write
add wave -noupdate -expand -group Caches /dcache_tb/DUT/way1_write
add wave -noupdate -expand -group Caches /dcache_tb/DUT/way0
add wave -noupdate -expand -group Caches /dcache_tb/DUT/way1
add wave -noupdate -expand -group dcif /dcache_tb/dcif/dhit
add wave -noupdate -expand -group dcif /dcache_tb/dcif/dmemREN
add wave -noupdate -expand -group dcif /dcache_tb/dcif/dmemWEN
add wave -noupdate -expand -group dcif /dcache_tb/dcif/dmemload
add wave -noupdate -expand -group dcif /dcache_tb/dcif/dmemstore
add wave -noupdate -expand -group dcif /dcache_tb/dcif/dmemaddr
add wave -noupdate -expand -group cif /dcache_tb/cif/dwait
add wave -noupdate -expand -group cif /dcache_tb/cif/dREN
add wave -noupdate -expand -group cif /dcache_tb/cif/dWEN
add wave -noupdate -expand -group cif /dcache_tb/cif/dload
add wave -noupdate -expand -group cif /dcache_tb/cif/dstore
add wave -noupdate -expand -group cif /dcache_tb/cif/daddr
add wave -noupdate -expand -group ram /dcache_tb/RAM/dbg_addr
add wave -noupdate -expand -group ram /dcache_tb/RAM/dbg_data_out
add wave -noupdate -expand -group ram /dcache_tb/RAM/mem
add wave -noupdate -expand -group ram /dcache_tb/RAM/dbg_data_out_reg
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {65554062025 ps} 0}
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
WaveRestoreZoom {65554055300 ps} {65554181300 ps}
