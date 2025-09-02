onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate -expand -group Global /alu_file_tb/CLK
add wave -noupdate -expand -group Global /alu_file_tb/nRST
add wave -noupdate -expand -group Global /alu_file_tb/TEST_ACTIVE
add wave -noupdate -expand -group Inputs /alu_file_tb/send_instruction/aluop
add wave -noupdate -expand -group Inputs /alu_file_tb/send_instruction/reg_a
add wave -noupdate -expand -group Inputs /alu_file_tb/send_instruction/reg_b
add wave -noupdate -expand -group Output /alu_file_tb/afif/out
add wave -noupdate -expand -group Output /alu_file_tb/afif/is_zero
add wave -noupdate -expand -group Output /alu_file_tb/afif/is_neg
add wave -noupdate -expand -group Output /alu_file_tb/afif/is_overflow
add wave -noupdate -expand -group Internal /alu_file_tb/afif/aluop
add wave -noupdate -expand -group Internal /alu_file_tb/afif/a
add wave -noupdate -expand -group Internal /alu_file_tb/afif/b
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {27140 ps} 0}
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
WaveRestoreZoom {0 ps} {56630 ps}
