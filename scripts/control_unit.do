onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate -expand -group System /control_unit_tb/CLK
add wave -noupdate -expand -group System /control_unit_tb/nRST
add wave -noupdate -expand -group System /control_unit_tb/current_instr
add wave -noupdate -expand -group Input /control_unit_tb/cuif/instr
add wave -noupdate -expand -group {Control Signals (Output)} /control_unit_tb/cuif/Jump
add wave -noupdate -expand -group {Control Signals (Output)} /control_unit_tb/cuif/Jalr
add wave -noupdate -expand -group {Control Signals (Output)} /control_unit_tb/cuif/Branch
add wave -noupdate -expand -group {Control Signals (Output)} /control_unit_tb/cuif/FlagSel
add wave -noupdate -expand -group {Control Signals (Output)} /control_unit_tb/cuif/ALUOp
add wave -noupdate -expand -group {Control Signals (Output)} /control_unit_tb/cuif/ALUSrcA
add wave -noupdate -expand -group {Control Signals (Output)} /control_unit_tb/cuif/ALUSrcB
add wave -noupdate -expand -group {Control Signals (Output)} /control_unit_tb/cuif/PcToReg
add wave -noupdate -expand -group {Control Signals (Output)} /control_unit_tb/cuif/MemToReg
add wave -noupdate -expand -group {Control Signals (Output)} /control_unit_tb/cuif/RegWrite
add wave -noupdate -expand -group {Control Signals (Output)} /control_unit_tb/cuif/MemRead
add wave -noupdate -expand -group {Control Signals (Output)} /control_unit_tb/cuif/MemWrite
add wave -noupdate -expand -group {Control Signals (Output)} /control_unit_tb/cuif/halt
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {115 ns} 0}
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
WaveRestoreZoom {0 ns} {529 ns}
