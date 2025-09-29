onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate -expand -group System /forward_unit_tb/CLK
add wave -noupdate -expand -group System /forward_unit_tb/nRST
add wave -noupdate -expand -group System -radix decimal /forward_unit_tb/TEST_ID
add wave -noupdate -expand -group Inputs -radix decimal /forward_unit_tb/fuif/rs1_ex
add wave -noupdate -expand -group Inputs -radix decimal /forward_unit_tb/fuif/rs2_ex
add wave -noupdate -expand -group Inputs -radix decimal /forward_unit_tb/fuif/rd_mem
add wave -noupdate -expand -group Inputs /forward_unit_tb/fuif/RegWrite_Mem
add wave -noupdate -expand -group Inputs -radix decimal /forward_unit_tb/fuif/rd_wb
add wave -noupdate -expand -group Inputs /forward_unit_tb/fuif/RegWrite_wb
add wave -noupdate -expand -group Outputs -radix binary /forward_unit_tb/fuif/ForwardA
add wave -noupdate -expand -group Outputs /forward_unit_tb/FA
add wave -noupdate -expand -group Outputs -radix binary /forward_unit_tb/fuif/ForwardB
add wave -noupdate -expand -group Outputs /forward_unit_tb/FB
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {34 ns} 0}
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
WaveRestoreZoom {0 ns} {126 ns}
