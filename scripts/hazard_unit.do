onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /hazard_unit_tb/CLK
add wave -noupdate /hazard_unit_tb/nRST
add wave -noupdate /hazard_unit_tb/TEST_ID
add wave -noupdate /hazard_unit_tb/huif/rd
add wave -noupdate /hazard_unit_tb/huif/instr
add wave -noupdate /hazard_unit_tb/huif/MemRead
add wave -noupdate /hazard_unit_tb/huif/NOP
add wave -noupdate /hazard_unit_tb/huif/ifidWEN
add wave -noupdate /hazard_unit_tb/huif/PCWrite
add wave -noupdate -expand -group {Jump Stuff} /hazard_unit_tb/huif/Jump
add wave -noupdate -expand -group {Jump Stuff} /hazard_unit_tb/huif/Jalr
add wave -noupdate -expand -group {Jump Stuff} /hazard_unit_tb/huif/Branch
add wave -noupdate -expand -group {Jump Stuff} /hazard_unit_tb/huif/branch_taken
add wave -noupdate -expand -group {Jump Stuff} /hazard_unit_tb/huif/jumping
add wave -noupdate -expand -group {Jump Stuff} /hazard_unit_tb/huif/next_pc_mux
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {53 ns} 0}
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
WaveRestoreZoom {41 ns} {109 ns}
