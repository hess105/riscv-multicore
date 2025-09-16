onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /system_tb/CLK
add wave -noupdate /system_tb/nRST
add wave -noupdate /system_tb/dbg_data_out_tb
add wave -noupdate /system_tb/cpu_track0/CPUID
add wave -noupdate /system_tb/cpu_track0/CLK
add wave -noupdate /system_tb/cpu_track0/enable_pc
add wave -noupdate /system_tb/cpu_track0/dhit
add wave -noupdate /system_tb/cpu_track0/funct3
add wave -noupdate /system_tb/cpu_track0/funct7
add wave -noupdate /system_tb/cpu_track0/opcode
add wave -noupdate /system_tb/cpu_track0/rsel1
add wave -noupdate /system_tb/cpu_track0/rsel2
add wave -noupdate /system_tb/cpu_track0/wsel
add wave -noupdate /system_tb/cpu_track0/instr
add wave -noupdate /system_tb/cpu_track0/pc
add wave -noupdate /system_tb/cpu_track0/next_pc
add wave -noupdate /system_tb/cpu_track0/branch_jump_target_pc
add wave -noupdate /system_tb/cpu_track0/imm32
add wave -noupdate /system_tb/cpu_track0/utype_upper20
add wave -noupdate /system_tb/cpu_track0/reg_file_wdat
add wave -noupdate /system_tb/cpu_track0/data_mem_read
add wave -noupdate /system_tb/cpu_track0/data_mem_write
add wave -noupdate /system_tb/cpu_track0/data_mem_addr
add wave -noupdate /system_tb/cpu_track0/data_mem_load
add wave -noupdate /system_tb/cpu_track0/data_mem_store
add wave -noupdate /system_tb/cpu_track0/presumed_reserve_addr
add wave -noupdate /system_tb/cpu_track0/last_opcode
add wave -noupdate /system_tb/cpu_track0/valid_instr
add wave -noupdate /system_tb/cpu_track0/saved_pc
add wave -noupdate /system_tb/cpu_track0/fp
add wave -noupdate /system_tb/cpu_track0/filename
add wave -noupdate /system_tb/cpu_track0/output_str
add wave -noupdate /system_tb/cpu_track0/temp_str
add wave -noupdate /system_tb/cpu_track0/ram_str
add wave -noupdate /system_tb/cpu_track0/instr_mnemonic
add wave -noupdate /system_tb/cpu_track0/operands
add wave -noupdate /system_tb/cpu_track0/rsel1_str
add wave -noupdate /system_tb/cpu_track0/rsel2_str
add wave -noupdate /system_tb/cpu_track0/wsel_str
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {231834 ps} 0}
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
WaveRestoreZoom {0 ps} {1 us}
