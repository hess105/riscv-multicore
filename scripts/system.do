onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /system_tb/CLK
add wave -noupdate /system_tb/nRST
add wave -noupdate -expand -group {Program Counter} /system_tb/DUT/CPU/DP/pcif/next_pc
add wave -noupdate -expand -group {Program Counter} /system_tb/DUT/CPU/DP/pcif/pcEN
add wave -noupdate -expand -group {Program Counter} /system_tb/DUT/CPU/DP/pcif/PC_INIT
add wave -noupdate -expand -group {Program Counter} /system_tb/DUT/CPU/DP/pcif/pc
add wave -noupdate -expand -group Datapath /system_tb/DUT/CPU/DP/dpif/halt
add wave -noupdate -expand -group Datapath /system_tb/DUT/CPU/DP/dpif/ihit
add wave -noupdate -expand -group Datapath /system_tb/DUT/CPU/DP/dpif/imemREN
add wave -noupdate -expand -group Datapath /system_tb/DUT/CPU/DP/dpif/imemload
add wave -noupdate -expand -group Datapath /system_tb/DUT/CPU/DP/dpif/imemaddr
add wave -noupdate -expand -group Datapath /system_tb/DUT/CPU/DP/dpif/dhit
add wave -noupdate -expand -group Datapath /system_tb/DUT/CPU/DP/dpif/datomic
add wave -noupdate -expand -group Datapath /system_tb/DUT/CPU/DP/dpif/dmemREN
add wave -noupdate -expand -group Datapath /system_tb/DUT/CPU/DP/dpif/dmemWEN
add wave -noupdate -expand -group Datapath /system_tb/DUT/CPU/DP/dpif/flushed
add wave -noupdate -expand -group Datapath /system_tb/DUT/CPU/DP/dpif/dmemload
add wave -noupdate -expand -group Datapath /system_tb/DUT/CPU/DP/dpif/dmemstore
add wave -noupdate -expand -group Datapath /system_tb/DUT/CPU/DP/dpif/dmemaddr
add wave -noupdate /system_tb/DUT/CPU/DP/icache_stall
add wave -noupdate /system_tb/DUT/CPU/DP/dcache_stall
add wave -noupdate -group {Control Unit} /system_tb/DUT/CPU/DP/cuif/instr
add wave -noupdate -group {Control Unit} /system_tb/DUT/CPU/DP/cuif/Jump
add wave -noupdate -group {Control Unit} /system_tb/DUT/CPU/DP/cuif/Jalr
add wave -noupdate -group {Control Unit} /system_tb/DUT/CPU/DP/cuif/Branch
add wave -noupdate -group {Control Unit} /system_tb/DUT/CPU/DP/cuif/FlagSel
add wave -noupdate -group {Control Unit} /system_tb/DUT/CPU/DP/cuif/ALUOp
add wave -noupdate -group {Control Unit} /system_tb/DUT/CPU/DP/cuif/ALUSrcA
add wave -noupdate -group {Control Unit} /system_tb/DUT/CPU/DP/cuif/ALUSrcB
add wave -noupdate -group {Control Unit} /system_tb/DUT/CPU/DP/cuif/PcToReg
add wave -noupdate -group {Control Unit} /system_tb/DUT/CPU/DP/cuif/MemToReg
add wave -noupdate -group {Control Unit} /system_tb/DUT/CPU/DP/cuif/RegWrite
add wave -noupdate -group {Control Unit} /system_tb/DUT/CPU/DP/cuif/MemRead
add wave -noupdate -group {Control Unit} /system_tb/DUT/CPU/DP/cuif/MemWrite
add wave -noupdate -group {Control Unit} /system_tb/DUT/CPU/DP/cuif/halt
add wave -noupdate -group {Immediate Generator} /system_tb/DUT/CPU/DP/ig/imgenif/instr
add wave -noupdate -group {Immediate Generator} /system_tb/DUT/CPU/DP/ig/imgenif/immediate
add wave -noupdate -group {Register File} /system_tb/DUT/CPU/DP/rfif/WEN
add wave -noupdate -group {Register File} /system_tb/DUT/CPU/DP/rfif/wsel
add wave -noupdate -group {Register File} /system_tb/DUT/CPU/DP/rfif/rsel1
add wave -noupdate -group {Register File} /system_tb/DUT/CPU/DP/rfif/rsel2
add wave -noupdate -group {Register File} /system_tb/DUT/CPU/DP/rfif/wdat
add wave -noupdate -group {Register File} /system_tb/DUT/CPU/DP/rfif/rdat1
add wave -noupdate -group {Register File} /system_tb/DUT/CPU/DP/rfif/rdat2
add wave -noupdate -group {Register File} /system_tb/DUT/CPU/DP/rf/register
add wave -noupdate -group ALU /system_tb/DUT/CPU/DP/auif/is_zero
add wave -noupdate -group ALU /system_tb/DUT/CPU/DP/auif/is_neg
add wave -noupdate -group ALU /system_tb/DUT/CPU/DP/auif/is_overflow
add wave -noupdate -group ALU /system_tb/DUT/CPU/DP/auif/aluop
add wave -noupdate -group ALU /system_tb/DUT/CPU/DP/auif/a
add wave -noupdate -group ALU /system_tb/DUT/CPU/DP/auif/b
add wave -noupdate -group ALU /system_tb/DUT/CPU/DP/auif/out
add wave -noupdate -group CCIF /system_tb/DUT/CPU/CC/ccif/CPUS
add wave -noupdate -group CCIF /system_tb/DUT/CPU/CC/ccif/iwait
add wave -noupdate -group CCIF /system_tb/DUT/CPU/CC/ccif/dwait
add wave -noupdate -group CCIF /system_tb/DUT/CPU/CC/ccif/iREN
add wave -noupdate -group CCIF /system_tb/DUT/CPU/CC/ccif/dREN
add wave -noupdate -group CCIF /system_tb/DUT/CPU/CC/ccif/dWEN
add wave -noupdate -group CCIF /system_tb/DUT/CPU/CC/ccif/iload
add wave -noupdate -group CCIF /system_tb/DUT/CPU/CC/ccif/dload
add wave -noupdate -group CCIF /system_tb/DUT/CPU/CC/ccif/dstore
add wave -noupdate -group CCIF /system_tb/DUT/CPU/CC/ccif/iaddr
add wave -noupdate -group CCIF /system_tb/DUT/CPU/CC/ccif/daddr
add wave -noupdate -group CCIF /system_tb/DUT/CPU/CC/ccif/ramWEN
add wave -noupdate -group CCIF /system_tb/DUT/CPU/CC/ccif/ramREN
add wave -noupdate -group CCIF /system_tb/DUT/CPU/CC/ccif/ramstate
add wave -noupdate -group CCIF /system_tb/DUT/CPU/CC/ccif/ramaddr
add wave -noupdate -group CCIF /system_tb/DUT/CPU/CC/ccif/ramstore
add wave -noupdate -group CCIF /system_tb/DUT/CPU/CC/ccif/ramload
add wave -noupdate -expand -group Dcache /system_tb/DUT/CPU/CM/DCACHE/state
add wave -noupdate -expand -group Dcache /system_tb/DUT/CPU/CM/DCACHE/next_state
add wave -noupdate -expand -group Dcache /system_tb/DUT/CPU/CM/DCACHE/old_state
add wave -noupdate -expand -group Dcache /system_tb/DUT/CPU/CM/DCACHE/way0
add wave -noupdate -expand -group Dcache /system_tb/DUT/CPU/CM/DCACHE/way1
add wave -noupdate -expand -group Dcache /system_tb/DUT/CPU/CM/DCACHE/last_recently_used
add wave -noupdate -expand -group Dcache /system_tb/DUT/CPU/CM/DCACHE/next_last_recently_used
add wave -noupdate -expand -group Dcache /system_tb/DUT/CPU/CM/DCACHE/daddr
add wave -noupdate -expand -group Dcache /system_tb/DUT/CPU/CM/DCACHE/hit_way0
add wave -noupdate -expand -group Dcache /system_tb/DUT/CPU/CM/DCACHE/hit_way1
add wave -noupdate -expand -group Dcache /system_tb/DUT/CPU/CM/DCACHE/dhit
add wave -noupdate -expand -group Dcache /system_tb/DUT/CPU/CM/DCACHE/hit_count
add wave -noupdate -expand -group Dcache /system_tb/DUT/CPU/CM/DCACHE/next_hit_count
add wave -noupdate -expand -group Dcache /system_tb/DUT/CPU/CM/DCACHE/idx
add wave -noupdate -expand -group Dcache /system_tb/DUT/CPU/CM/DCACHE/next_idx
add wave -noupdate -expand -group Dcache /system_tb/DUT/CPU/CM/DCACHE/evict_way1
add wave -noupdate -expand -group Dcache /system_tb/DUT/CPU/CM/DCACHE/victim_dirty
add wave -noupdate -group Icache /system_tb/DUT/CPU/CM/ICACHE/current_state
add wave -noupdate -group Icache /system_tb/DUT/CPU/CM/ICACHE/next_state
add wave -noupdate -group Icache /system_tb/DUT/CPU/CM/ICACHE/cache_mem
add wave -noupdate -group Icache /system_tb/DUT/CPU/CM/ICACHE/cache_output
add wave -noupdate -group Icache /system_tb/DUT/CPU/CM/ICACHE/addr
add wave -noupdate -group Icache /system_tb/DUT/CPU/CM/ICACHE/index
add wave -noupdate -group Icache /system_tb/DUT/CPU/CM/ICACHE/tag
add wave -noupdate -group Icache /system_tb/DUT/CPU/CM/ICACHE/bytoff
add wave -noupdate -group {Hazard Unit} /system_tb/DUT/CPU/DP/huif/rd
add wave -noupdate -group {Hazard Unit} /system_tb/DUT/CPU/DP/huif/instr
add wave -noupdate -group {Hazard Unit} /system_tb/DUT/CPU/DP/huif/MemRead
add wave -noupdate -group {Hazard Unit} /system_tb/DUT/CPU/DP/huif/NOP
add wave -noupdate -group {Hazard Unit} /system_tb/DUT/CPU/DP/huif/PCWrite
add wave -noupdate -group {Hazard Unit} /system_tb/DUT/CPU/DP/huif/ifidWEN
add wave -noupdate -group {Hazard Unit} /system_tb/DUT/CPU/DP/huif/Jump
add wave -noupdate -group {Hazard Unit} /system_tb/DUT/CPU/DP/huif/Jalr
add wave -noupdate -group {Hazard Unit} /system_tb/DUT/CPU/DP/huif/Branch
add wave -noupdate -group {Hazard Unit} /system_tb/DUT/CPU/DP/huif/branch_taken
add wave -noupdate -group {Hazard Unit} /system_tb/DUT/CPU/DP/huif/jumping
add wave -noupdate -group {Hazard Unit} /system_tb/DUT/CPU/DP/huif/next_pc_mux
add wave -noupdate -group {Forward Unit} /system_tb/DUT/CPU/DP/fuif/rs1_ex
add wave -noupdate -group {Forward Unit} /system_tb/DUT/CPU/DP/fuif/rs2_ex
add wave -noupdate -group {Forward Unit} /system_tb/DUT/CPU/DP/fuif/rd_mem
add wave -noupdate -group {Forward Unit} /system_tb/DUT/CPU/DP/fuif/RegWrite_mem
add wave -noupdate -group {Forward Unit} /system_tb/DUT/CPU/DP/fuif/rd_wb
add wave -noupdate -group {Forward Unit} /system_tb/DUT/CPU/DP/fuif/RegWrite_wb
add wave -noupdate -group {Forward Unit} /system_tb/DUT/CPU/DP/fuif/ForwardA
add wave -noupdate -group {Forward Unit} /system_tb/DUT/CPU/DP/fuif/ForwardB
add wave -noupdate -divider {Pipeline Registers}
add wave -noupdate -group IFID /system_tb/DUT/CPU/DP/ifid/halt_out
add wave -noupdate -group IFID /system_tb/DUT/CPU/DP/ifid/instr_out
add wave -noupdate -group IFID /system_tb/DUT/CPU/DP/ifid/pc_out
add wave -noupdate -group IFID /system_tb/DUT/CPU/DP/ifid/enable
add wave -noupdate -group IFID /system_tb/DUT/CPU/DP/ifid/flush
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP/idex/halt_out
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP/idex/enable
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP/idex/flush
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP/idex/pc_out
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP/idex/instr_out
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP/idex/imm_out
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP/idex/rdat1_out
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP/idex/rdat2_out
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP/idex/rd_out
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP/idex/rs1_out
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP/idex/rs2_out
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP/idex/RegWrite_out
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP/idex/MemToReg_out
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP/idex/MemRead_out
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP/idex/MemWrite_out
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP/idex/PcToReg_out
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP/idex/Jump_out
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP/idex/Jalr_out
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP/idex/Branch_out
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP/idex/ALUOp_out
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP/idex/FlagSel_out
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP/idex/ALUSrcA_out
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP/idex/ALUSrcB_out
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP/idex/br_target_out
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP/idex/jal_target_out
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP/idex/jalr_target_out
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP/exme/halt_out
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP/exme/enable
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP/exme/flush
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP/exme/pc_out
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP/exme/ALUOut_out
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP/exme/rdat2_out
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP/exme/instr_out
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP/exme/rd_out
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP/exme/RegWrite_out
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP/exme/MemToReg_out
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP/exme/MemRead_out
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP/exme/MemWrite_out
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP/exme/PcToReg_out
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP/exme/Jump_out
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP/exme/Jalr_out
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP/exme/Branch_out
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP/exme/Branch_Taken_out
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP/exme/br_target_out
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP/exme/jal_target_out
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP/exme/jalr_target_out
add wave -noupdate -group MEWB /system_tb/DUT/CPU/DP/mewb/halt_out
add wave -noupdate -group MEWB /system_tb/DUT/CPU/DP/mewb/enable
add wave -noupdate -group MEWB /system_tb/DUT/CPU/DP/mewb/flush
add wave -noupdate -group MEWB /system_tb/DUT/CPU/DP/mewb/pc_out
add wave -noupdate -group MEWB /system_tb/DUT/CPU/DP/mewb/ALUOut_out
add wave -noupdate -group MEWB /system_tb/DUT/CPU/DP/mewb/dmem_out
add wave -noupdate -group MEWB /system_tb/DUT/CPU/DP/mewb/rd_out
add wave -noupdate -group MEWB /system_tb/DUT/CPU/DP/mewb/RegWrite_out
add wave -noupdate -group MEWB /system_tb/DUT/CPU/DP/mewb/MemToReg_out
add wave -noupdate -group MEWB /system_tb/DUT/CPU/DP/mewb/PcToReg_out
add wave -noupdate -expand -group RAM /system_tb/DUT/RAM/rstate
add wave -noupdate -expand -group RAM /system_tb/DUT/RAM/halt
add wave -noupdate -expand -group RAM /system_tb/DUT/RAM/dbg_addr
add wave -noupdate -expand -group RAM /system_tb/DUT/RAM/dbg_data_out
add wave -noupdate -expand -group RAM /system_tb/DUT/RAM/mem
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {656964759 ps} 0}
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
WaveRestoreZoom {656940163 ps} {657297887 ps}
