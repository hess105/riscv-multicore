onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate -expand -group Global /alu_file_tb/CLK
add wave -noupdate -expand -group Global -color Red -itemcolor White -radixenum symbolic /alu_file_tb/send_instruction/aluop
add wave -noupdate -expand -group Inputs -color Violet -radix decimal -childformat {{{/alu_file_tb/afif/a[31]} -radix decimal} {{/alu_file_tb/afif/a[30]} -radix decimal} {{/alu_file_tb/afif/a[29]} -radix decimal} {{/alu_file_tb/afif/a[28]} -radix decimal} {{/alu_file_tb/afif/a[27]} -radix decimal} {{/alu_file_tb/afif/a[26]} -radix decimal} {{/alu_file_tb/afif/a[25]} -radix decimal} {{/alu_file_tb/afif/a[24]} -radix decimal} {{/alu_file_tb/afif/a[23]} -radix decimal} {{/alu_file_tb/afif/a[22]} -radix decimal} {{/alu_file_tb/afif/a[21]} -radix decimal} {{/alu_file_tb/afif/a[20]} -radix decimal} {{/alu_file_tb/afif/a[19]} -radix decimal} {{/alu_file_tb/afif/a[18]} -radix decimal} {{/alu_file_tb/afif/a[17]} -radix decimal} {{/alu_file_tb/afif/a[16]} -radix decimal} {{/alu_file_tb/afif/a[15]} -radix decimal} {{/alu_file_tb/afif/a[14]} -radix decimal} {{/alu_file_tb/afif/a[13]} -radix decimal} {{/alu_file_tb/afif/a[12]} -radix decimal} {{/alu_file_tb/afif/a[11]} -radix decimal} {{/alu_file_tb/afif/a[10]} -radix decimal} {{/alu_file_tb/afif/a[9]} -radix decimal} {{/alu_file_tb/afif/a[8]} -radix decimal} {{/alu_file_tb/afif/a[7]} -radix decimal} {{/alu_file_tb/afif/a[6]} -radix decimal} {{/alu_file_tb/afif/a[5]} -radix decimal} {{/alu_file_tb/afif/a[4]} -radix decimal} {{/alu_file_tb/afif/a[3]} -radix decimal} {{/alu_file_tb/afif/a[2]} -radix decimal} {{/alu_file_tb/afif/a[1]} -radix decimal} {{/alu_file_tb/afif/a[0]} -radix decimal}} -subitemconfig {{/alu_file_tb/afif/a[31]} {-color Violet -radix decimal} {/alu_file_tb/afif/a[30]} {-color Violet -radix decimal} {/alu_file_tb/afif/a[29]} {-color Violet -radix decimal} {/alu_file_tb/afif/a[28]} {-color Violet -radix decimal} {/alu_file_tb/afif/a[27]} {-color Violet -radix decimal} {/alu_file_tb/afif/a[26]} {-color Violet -radix decimal} {/alu_file_tb/afif/a[25]} {-color Violet -radix decimal} {/alu_file_tb/afif/a[24]} {-color Violet -radix decimal} {/alu_file_tb/afif/a[23]} {-color Violet -radix decimal} {/alu_file_tb/afif/a[22]} {-color Violet -radix decimal} {/alu_file_tb/afif/a[21]} {-color Violet -radix decimal} {/alu_file_tb/afif/a[20]} {-color Violet -radix decimal} {/alu_file_tb/afif/a[19]} {-color Violet -radix decimal} {/alu_file_tb/afif/a[18]} {-color Violet -radix decimal} {/alu_file_tb/afif/a[17]} {-color Violet -radix decimal} {/alu_file_tb/afif/a[16]} {-color Violet -radix decimal} {/alu_file_tb/afif/a[15]} {-color Violet -radix decimal} {/alu_file_tb/afif/a[14]} {-color Violet -radix decimal} {/alu_file_tb/afif/a[13]} {-color Violet -radix decimal} {/alu_file_tb/afif/a[12]} {-color Violet -radix decimal} {/alu_file_tb/afif/a[11]} {-color Violet -radix decimal} {/alu_file_tb/afif/a[10]} {-color Violet -radix decimal} {/alu_file_tb/afif/a[9]} {-color Violet -radix decimal} {/alu_file_tb/afif/a[8]} {-color Violet -radix decimal} {/alu_file_tb/afif/a[7]} {-color Violet -radix decimal} {/alu_file_tb/afif/a[6]} {-color Violet -radix decimal} {/alu_file_tb/afif/a[5]} {-color Violet -radix decimal} {/alu_file_tb/afif/a[4]} {-color Violet -radix decimal} {/alu_file_tb/afif/a[3]} {-color Violet -radix decimal} {/alu_file_tb/afif/a[2]} {-color Violet -radix decimal} {/alu_file_tb/afif/a[1]} {-color Violet -radix decimal} {/alu_file_tb/afif/a[0]} {-color Violet -radix decimal}} /alu_file_tb/afif/a
add wave -noupdate -expand -group Inputs -radix decimal /alu_file_tb/afif/b
add wave -noupdate -expand -group Inputs -color Gold /alu_file_tb/afif/aluop
add wave -noupdate -expand -group Output -radix decimal /alu_file_tb/afif/out
add wave -noupdate -expand -group Output /alu_file_tb/afif/is_zero
add wave -noupdate -expand -group Output /alu_file_tb/afif/is_neg
add wave -noupdate -expand -group Output /alu_file_tb/afif/is_overflow
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {46097 ps} 0}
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
WaveRestoreZoom {27300 ps} {118300 ps}
