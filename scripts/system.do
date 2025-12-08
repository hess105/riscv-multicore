onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /system_tb/CLK
add wave -noupdate /system_tb/nRST
add wave -noupdate -expand -group {CC MemCtrl} /system_tb/DUT/CPU/CC/dhit
add wave -noupdate -expand -group {CC MemCtrl} /system_tb/DUT/CPU/CC/state
add wave -noupdate -expand -group {CC MemCtrl} /system_tb/DUT/CPU/CC/snoop_target
add wave -noupdate -expand -group {CC MemCtrl} /system_tb/DUT/CPU/CC/next_snoop_target
add wave -noupdate -expand -group {CC MemCtrl} /system_tb/DUT/CPU/CC/cache_request
add wave -noupdate -group CCIF -expand /system_tb/DUT/CPU/ccif/iwait
add wave -noupdate -group CCIF /system_tb/DUT/CPU/ccif/dwait
add wave -noupdate -group CCIF -expand /system_tb/DUT/CPU/ccif/iREN
add wave -noupdate -group CCIF /system_tb/DUT/CPU/ccif/dREN
add wave -noupdate -group CCIF -expand /system_tb/DUT/CPU/ccif/dWEN
add wave -noupdate -group CCIF /system_tb/DUT/CPU/ccif/iload
add wave -noupdate -group CCIF /system_tb/DUT/CPU/ccif/dload
add wave -noupdate -group CCIF /system_tb/DUT/CPU/ccif/dstore
add wave -noupdate -group CCIF /system_tb/DUT/CPU/ccif/iaddr
add wave -noupdate -group CCIF /system_tb/DUT/CPU/ccif/daddr
add wave -noupdate -group CCIF /system_tb/DUT/CPU/ccif/ccwait
add wave -noupdate -group CCIF /system_tb/DUT/CPU/ccif/ccinv
add wave -noupdate -group CCIF /system_tb/DUT/CPU/ccif/ccwrite
add wave -noupdate -group CCIF /system_tb/DUT/CPU/ccif/cctrans
add wave -noupdate -group CCIF /system_tb/DUT/CPU/ccif/ccsnoopaddr
add wave -noupdate -group CCIF /system_tb/DUT/CPU/ccif/ramWEN
add wave -noupdate -group CCIF /system_tb/DUT/CPU/ccif/ramREN
add wave -noupdate -group CCIF /system_tb/DUT/CPU/ccif/ramstate
add wave -noupdate -group CCIF /system_tb/DUT/CPU/ccif/ramaddr
add wave -noupdate -group CCIF /system_tb/DUT/CPU/ccif/ramstore
add wave -noupdate -group CCIF /system_tb/DUT/CPU/ccif/ramload
add wave -noupdate -expand -group RAM /system_tb/DUT/RAM/rstate
add wave -noupdate -expand -group RAM /system_tb/DUT/RAM/halt
add wave -noupdate -expand -group RAM /system_tb/DUT/RAM/dbg_addr
add wave -noupdate -expand -group RAM /system_tb/DUT/RAM/dbg_data_out
add wave -noupdate -expand -group RAM /system_tb/DUT/RAM/mem
add wave -noupdate -divider CPU0
add wave -noupdate /system_tb/DUT/CPU/dcif0/halt
add wave -noupdate /system_tb/DUT/CPU/dcif0/ihit
add wave -noupdate /system_tb/DUT/CPU/dcif0/dhit
add wave -noupdate /system_tb/DUT/CPU/dcif0/imemaddr
add wave -noupdate /system_tb/DUT/CPU/dcif0/imemload
add wave -noupdate /system_tb/DUT/CPU/DP0/exme/instr_out
add wave -noupdate /system_tb/DUT/CPU/DP0/pcif/pc
add wave -noupdate -group IFID /system_tb/DUT/CPU/DP0/ifid/enable
add wave -noupdate -group IFID /system_tb/DUT/CPU/DP0/ifid/flush
add wave -noupdate -group IFID /system_tb/DUT/CPU/DP0/ifid/halt_in
add wave -noupdate -group IFID /system_tb/DUT/CPU/DP0/ifid/halt_out
add wave -noupdate -group IFID /system_tb/DUT/CPU/DP0/ifid/instr_in
add wave -noupdate -group IFID /system_tb/DUT/CPU/DP0/ifid/instr_out
add wave -noupdate -group IFID /system_tb/DUT/CPU/DP0/ifid/pc_in
add wave -noupdate -group IFID /system_tb/DUT/CPU/DP0/ifid/pc_out
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP0/pcif/next_pc
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP0/idex/enable
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP0/idex/flush
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP0/idex/halt_in
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP0/idex/halt_out
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP0/idex/pc_in
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP0/idex/pc_out
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP0/idex/instr_in
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP0/idex/instr_out
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP0/idex/rdat1_in
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP0/idex/rdat1_out
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP0/idex/rdat2_in
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP0/idex/rdat2_out
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP0/idex/rd_in
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP0/idex/rd_out
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP0/idex/rs1_in
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP0/idex/rs1_out
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP0/idex/rs2_in
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP0/idex/rs2_out
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP0/idex/imm_in
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP0/idex/imm_out
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP0/idex/RegWrite_in
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP0/idex/RegWrite_out
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP0/idex/MemToReg_in
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP0/idex/MemToReg_out
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP0/idex/MemRead_in
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP0/idex/MemRead_out
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP0/idex/MemWrite_in
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP0/idex/MemWrite_out
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP0/idex/PcToReg_in
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP0/idex/PcToReg_out
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP0/idex/Jump_in
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP0/idex/Jump_out
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP0/idex/Jalr_in
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP0/idex/Jalr_out
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP0/idex/Branch_in
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP0/idex/Branch_out
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP0/idex/Datomic_in
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP0/idex/Datomic_out
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP0/idex/ALUOp_in
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP0/idex/ALUOp_out
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP0/idex/FlagSel_in
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP0/idex/FlagSel_out
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP0/idex/ALUSrcA_in
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP0/idex/ALUSrcA_out
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP0/idex/ALUSrcB_in
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP0/idex/ALUSrcB_out
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP0/idex/br_target_in
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP0/idex/br_target_out
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP0/idex/jal_target_in
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP0/idex/jal_target_out
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP0/idex/jalr_target_in
add wave -noupdate -group IDEX /system_tb/DUT/CPU/DP0/idex/jalr_target_out
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP0/exme/enable
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP0/exme/flush
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP0/exme/halt_in
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP0/exme/halt_out
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP0/exme/pc_in
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP0/exme/pc_out
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP0/exme/rdat2_in
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP0/exme/rdat2_out
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP0/exme/instr_in
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP0/exme/instr_out
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP0/exme/rd_in
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP0/exme/rd_out
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP0/exme/RegWrite_in
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP0/exme/RegWrite_out
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP0/exme/MemToReg_in
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP0/exme/MemToReg_out
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP0/exme/MemRead_in
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP0/exme/MemRead_out
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP0/exme/MemWrite_in
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP0/exme/MemWrite_out
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP0/exme/PcToReg_in
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP0/exme/PcToReg_out
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP0/exme/Datomic_in
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP0/exme/Datomic_out
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP0/exme/ALUOut_in
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP0/exme/ALUOut_out
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP0/exme/Jump_in
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP0/exme/Jump_out
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP0/exme/Jalr_in
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP0/exme/Jalr_out
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP0/exme/Branch_in
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP0/exme/Branch_out
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP0/exme/Branch_Taken_in
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP0/exme/Branch_Taken_out
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP0/exme/br_target_in
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP0/exme/br_target_out
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP0/exme/jal_target_in
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP0/exme/jal_target_out
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP0/exme/jalr_target_in
add wave -noupdate -group EXME /system_tb/DUT/CPU/DP0/exme/jalr_target_out
add wave -noupdate -group MEWB /system_tb/DUT/CPU/DP0/mewb/enable
add wave -noupdate -group MEWB /system_tb/DUT/CPU/DP0/mewb/flush
add wave -noupdate -group MEWB /system_tb/DUT/CPU/DP0/mewb/halt_in
add wave -noupdate -group MEWB /system_tb/DUT/CPU/DP0/mewb/halt_out
add wave -noupdate -group MEWB /system_tb/DUT/CPU/DP0/mewb/pc_in
add wave -noupdate -group MEWB /system_tb/DUT/CPU/DP0/mewb/pc_out
add wave -noupdate -group MEWB /system_tb/DUT/CPU/DP0/mewb/ALUOut_in
add wave -noupdate -group MEWB /system_tb/DUT/CPU/DP0/mewb/ALUOut_out
add wave -noupdate -group MEWB /system_tb/DUT/CPU/DP0/mewb/instr_in
add wave -noupdate -group MEWB /system_tb/DUT/CPU/DP0/mewb/instr_out
add wave -noupdate -group MEWB /system_tb/DUT/CPU/DP0/mewb/rd_in
add wave -noupdate -group MEWB /system_tb/DUT/CPU/DP0/mewb/rd_out
add wave -noupdate -group MEWB /system_tb/DUT/CPU/DP0/mewb/RegWrite_in
add wave -noupdate -group MEWB /system_tb/DUT/CPU/DP0/mewb/RegWrite_out
add wave -noupdate -group MEWB /system_tb/DUT/CPU/DP0/mewb/MemToReg_in
add wave -noupdate -group MEWB /system_tb/DUT/CPU/DP0/mewb/MemToReg_out
add wave -noupdate -group MEWB /system_tb/DUT/CPU/DP0/mewb/PcToReg_in
add wave -noupdate -group MEWB /system_tb/DUT/CPU/DP0/mewb/PcToReg_out
add wave -noupdate -group MEWB /system_tb/DUT/CPU/DP0/mewb/dmem_in
add wave -noupdate -group MEWB /system_tb/DUT/CPU/DP0/mewb/dmem_out
add wave -noupdate -group DCACHE0 /system_tb/DUT/CPU/dcif0/datomic
add wave -noupdate -group DCACHE0 /system_tb/DUT/CPU/CM0/DCACHE/link_addr
add wave -noupdate -group DCACHE0 /system_tb/DUT/CPU/CM0/DCACHE/next_link_addr
add wave -noupdate -group DCACHE0 /system_tb/DUT/CPU/CM0/DCACHE/link_valid
add wave -noupdate -group DCACHE0 /system_tb/DUT/CPU/CM0/DCACHE/next_link_valid
add wave -noupdate -group DCACHE0 /system_tb/DUT/CPU/CM0/DCACHE/dhit
add wave -noupdate -group DCACHE0 /system_tb/DUT/CPU/CM0/DCACHE/state
add wave -noupdate -group DCACHE0 /system_tb/DUT/CPU/CM0/DCACHE/way0
add wave -noupdate -group DCACHE0 /system_tb/DUT/CPU/CM0/DCACHE/way1
add wave -noupdate -group DCACHE0 /system_tb/DUT/CPU/CM0/DCACHE/daddr
add wave -noupdate -group DCACHE0 /system_tb/DUT/CPU/CM0/DCACHE/daddr_l
add wave -noupdate -group DCACHE0 /system_tb/DUT/CPU/CM0/DCACHE/hit_way0
add wave -noupdate -group DCACHE0 /system_tb/DUT/CPU/CM0/DCACHE/hit_way1
add wave -noupdate -group DCACHE0 /system_tb/DUT/CPU/CM0/DCACHE/hit_count
add wave -noupdate -group DCACHE0 /system_tb/DUT/CPU/CM0/DCACHE/snoop_addr
add wave -noupdate -group DCACHE0 /system_tb/DUT/CPU/CM0/DCACHE/snoop_hit_way0
add wave -noupdate -group DCACHE0 /system_tb/DUT/CPU/CM0/DCACHE/snoop_hit_way1
add wave -noupdate -group dcif0 /system_tb/DUT/CPU/dcif0/halt
add wave -noupdate -group dcif0 /system_tb/DUT/CPU/dcif0/ihit
add wave -noupdate -group dcif0 /system_tb/DUT/CPU/dcif0/imemREN
add wave -noupdate -group dcif0 /system_tb/DUT/CPU/dcif0/imemload
add wave -noupdate -group dcif0 /system_tb/DUT/CPU/dcif0/imemaddr
add wave -noupdate -group dcif0 /system_tb/DUT/CPU/dcif0/dhit
add wave -noupdate -group dcif0 /system_tb/DUT/CPU/dcif0/datomic
add wave -noupdate -group dcif0 /system_tb/DUT/CPU/dcif0/dmemREN
add wave -noupdate -group dcif0 /system_tb/DUT/CPU/dcif0/dmemWEN
add wave -noupdate -group dcif0 /system_tb/DUT/CPU/dcif0/flushed
add wave -noupdate -group dcif0 /system_tb/DUT/CPU/dcif0/dmemload
add wave -noupdate -group dcif0 /system_tb/DUT/CPU/dcif0/dmemstore
add wave -noupdate -group dcif0 /system_tb/DUT/CPU/dcif0/dmemaddr
add wave -noupdate /system_tb/DUT/CPU/DP0/rf/register
add wave -noupdate -group ICACHE0 /system_tb/DUT/CPU/CM0/ICACHE/current_state
add wave -noupdate -group ICACHE0 /system_tb/DUT/CPU/CM0/ICACHE/cache_mem
add wave -noupdate -group ICACHE0 /system_tb/DUT/CPU/CM0/ICACHE/cache_output
add wave -noupdate -group ICACHE0 /system_tb/DUT/CPU/CM0/ICACHE/addr
add wave -noupdate -group ICACHE0 /system_tb/DUT/CPU/CM0/ICACHE/index
add wave -noupdate -group ICACHE0 /system_tb/DUT/CPU/CM0/ICACHE/tag
add wave -noupdate -group ICACHE0 /system_tb/DUT/CPU/CM0/ICACHE/bytoff
add wave -noupdate -divider CPU1
add wave -noupdate /system_tb/DUT/CPU/dcif1/halt
add wave -noupdate /system_tb/DUT/CPU/dcif1/ihit
add wave -noupdate /system_tb/DUT/CPU/dcif1/dhit
add wave -noupdate /system_tb/DUT/CPU/dcif1/imemload
add wave -noupdate /system_tb/DUT/CPU/dcif1/imemaddr
add wave -noupdate /system_tb/DUT/CPU/DP1/pcif/pc
add wave -noupdate /system_tb/DUT/CPU/DP1/pcif/next_pc
add wave -noupdate -group DCACHE1 /system_tb/DUT/CPU/CM1/DCACHE/link_addr
add wave -noupdate -group DCACHE1 /system_tb/DUT/CPU/CM1/DCACHE/next_link_addr
add wave -noupdate -group DCACHE1 /system_tb/DUT/CPU/CM1/DCACHE/link_valid
add wave -noupdate -group DCACHE1 /system_tb/DUT/CPU/CM1/DCACHE/next_link_valid
add wave -noupdate -group DCACHE1 /system_tb/DUT/CPU/CM1/DCACHE/dhit
add wave -noupdate -group DCACHE1 /system_tb/DUT/CPU/CM1/DCACHE/state
add wave -noupdate -group DCACHE1 /system_tb/DUT/CPU/CM1/DCACHE/way0
add wave -noupdate -group DCACHE1 /system_tb/DUT/CPU/CM1/DCACHE/way1
add wave -noupdate -group DCACHE1 /system_tb/DUT/CPU/CM1/DCACHE/daddr
add wave -noupdate -group DCACHE1 /system_tb/DUT/CPU/CM1/DCACHE/daddr_l
add wave -noupdate -group DCACHE1 /system_tb/DUT/CPU/CM1/DCACHE/hit_way0
add wave -noupdate -group DCACHE1 /system_tb/DUT/CPU/CM1/DCACHE/hit_way1
add wave -noupdate -group DCACHE1 /system_tb/DUT/CPU/CM1/DCACHE/hit_count
add wave -noupdate -group DCACHE1 /system_tb/DUT/CPU/CM1/DCACHE/snoop_addr
add wave -noupdate -group DCACHE1 /system_tb/DUT/CPU/CM1/DCACHE/snoop_hit_way0
add wave -noupdate -group DCACHE1 /system_tb/DUT/CPU/CM1/DCACHE/snoop_hit_way1
add wave -noupdate -group dcif1 /system_tb/DUT/CPU/dcif1/halt
add wave -noupdate -group dcif1 /system_tb/DUT/CPU/dcif1/ihit
add wave -noupdate -group dcif1 /system_tb/DUT/CPU/dcif1/imemREN
add wave -noupdate -group dcif1 /system_tb/DUT/CPU/dcif1/imemload
add wave -noupdate -group dcif1 /system_tb/DUT/CPU/dcif1/imemaddr
add wave -noupdate -group dcif1 /system_tb/DUT/CPU/dcif1/dhit
add wave -noupdate -group dcif1 /system_tb/DUT/CPU/dcif1/datomic
add wave -noupdate -group dcif1 /system_tb/DUT/CPU/dcif1/dmemREN
add wave -noupdate -group dcif1 /system_tb/DUT/CPU/dcif1/dmemWEN
add wave -noupdate -group dcif1 /system_tb/DUT/CPU/dcif1/flushed
add wave -noupdate -group dcif1 /system_tb/DUT/CPU/dcif1/dmemload
add wave -noupdate -group dcif1 /system_tb/DUT/CPU/dcif1/dmemstore
add wave -noupdate -group dcif1 /system_tb/DUT/CPU/dcif1/dmemaddr
add wave -noupdate /system_tb/DUT/CPU/DP1/rf/register
add wave -noupdate -group ICACHE1 /system_tb/DUT/CPU/CM1/ICACHE/current_state
add wave -noupdate -group ICACHE1 /system_tb/DUT/CPU/CM1/ICACHE/cache_mem
add wave -noupdate -group ICACHE1 /system_tb/DUT/CPU/CM1/ICACHE/cache_output
add wave -noupdate -group ICACHE1 /system_tb/DUT/CPU/CM1/ICACHE/addr
add wave -noupdate -group ICACHE1 /system_tb/DUT/CPU/CM1/ICACHE/index
add wave -noupdate -group ICACHE1 /system_tb/DUT/CPU/CM1/ICACHE/tag
add wave -noupdate -group ICACHE1 /system_tb/DUT/CPU/CM1/ICACHE/bytoff
add wave -noupdate -group MEWB1 /system_tb/DUT/CPU/DP1/mewb/enable
add wave -noupdate -group MEWB1 /system_tb/DUT/CPU/DP1/mewb/flush
add wave -noupdate -group MEWB1 /system_tb/DUT/CPU/DP1/mewb/halt_in
add wave -noupdate -group MEWB1 /system_tb/DUT/CPU/DP1/mewb/halt_out
add wave -noupdate -group MEWB1 /system_tb/DUT/CPU/DP1/mewb/pc_in
add wave -noupdate -group MEWB1 /system_tb/DUT/CPU/DP1/mewb/pc_out
add wave -noupdate -group MEWB1 /system_tb/DUT/CPU/DP1/mewb/ALUOut_in
add wave -noupdate -group MEWB1 /system_tb/DUT/CPU/DP1/mewb/ALUOut_out
add wave -noupdate -group MEWB1 /system_tb/DUT/CPU/DP1/mewb/instr_in
add wave -noupdate -group MEWB1 /system_tb/DUT/CPU/DP1/mewb/instr_out
add wave -noupdate -group MEWB1 /system_tb/DUT/CPU/DP1/mewb/rd_in
add wave -noupdate -group MEWB1 /system_tb/DUT/CPU/DP1/mewb/rd_out
add wave -noupdate -group MEWB1 /system_tb/DUT/CPU/DP1/mewb/RegWrite_in
add wave -noupdate -group MEWB1 /system_tb/DUT/CPU/DP1/mewb/RegWrite_out
add wave -noupdate -group MEWB1 /system_tb/DUT/CPU/DP1/mewb/MemToReg_in
add wave -noupdate -group MEWB1 /system_tb/DUT/CPU/DP1/mewb/MemToReg_out
add wave -noupdate -group MEWB1 /system_tb/DUT/CPU/DP1/mewb/PcToReg_in
add wave -noupdate -group MEWB1 /system_tb/DUT/CPU/DP1/mewb/PcToReg_out
add wave -noupdate -group MEWB1 /system_tb/DUT/CPU/DP1/mewb/dmem_in
add wave -noupdate -group MEWB1 /system_tb/DUT/CPU/DP1/mewb/dmem_out
add wave -noupdate -group EXME1 /system_tb/DUT/CPU/DP1/exme/enable
add wave -noupdate -group EXME1 /system_tb/DUT/CPU/DP1/exme/flush
add wave -noupdate -group EXME1 /system_tb/DUT/CPU/DP1/exme/halt_in
add wave -noupdate -group EXME1 /system_tb/DUT/CPU/DP1/exme/halt_out
add wave -noupdate -group EXME1 /system_tb/DUT/CPU/DP1/exme/pc_in
add wave -noupdate -group EXME1 /system_tb/DUT/CPU/DP1/exme/pc_out
add wave -noupdate -group EXME1 /system_tb/DUT/CPU/DP1/exme/rdat2_in
add wave -noupdate -group EXME1 /system_tb/DUT/CPU/DP1/exme/rdat2_out
add wave -noupdate -group EXME1 /system_tb/DUT/CPU/DP1/exme/instr_in
add wave -noupdate -group EXME1 /system_tb/DUT/CPU/DP1/exme/instr_out
add wave -noupdate -group EXME1 /system_tb/DUT/CPU/DP1/exme/rd_in
add wave -noupdate -group EXME1 /system_tb/DUT/CPU/DP1/exme/rd_out
add wave -noupdate -group EXME1 /system_tb/DUT/CPU/DP1/exme/RegWrite_in
add wave -noupdate -group EXME1 /system_tb/DUT/CPU/DP1/exme/RegWrite_out
add wave -noupdate -group EXME1 /system_tb/DUT/CPU/DP1/exme/MemToReg_in
add wave -noupdate -group EXME1 /system_tb/DUT/CPU/DP1/exme/MemToReg_out
add wave -noupdate -group EXME1 /system_tb/DUT/CPU/DP1/exme/MemRead_in
add wave -noupdate -group EXME1 /system_tb/DUT/CPU/DP1/exme/MemRead_out
add wave -noupdate -group EXME1 /system_tb/DUT/CPU/DP1/exme/MemWrite_in
add wave -noupdate -group EXME1 /system_tb/DUT/CPU/DP1/exme/MemWrite_out
add wave -noupdate -group EXME1 /system_tb/DUT/CPU/DP1/exme/PcToReg_in
add wave -noupdate -group EXME1 /system_tb/DUT/CPU/DP1/exme/PcToReg_out
add wave -noupdate -group EXME1 /system_tb/DUT/CPU/DP1/exme/Datomic_in
add wave -noupdate -group EXME1 /system_tb/DUT/CPU/DP1/exme/Datomic_out
add wave -noupdate -group EXME1 /system_tb/DUT/CPU/DP1/exme/ALUOut_in
add wave -noupdate -group EXME1 /system_tb/DUT/CPU/DP1/exme/ALUOut_out
add wave -noupdate -group EXME1 /system_tb/DUT/CPU/DP1/exme/Jump_in
add wave -noupdate -group EXME1 /system_tb/DUT/CPU/DP1/exme/Jump_out
add wave -noupdate -group EXME1 /system_tb/DUT/CPU/DP1/exme/Jalr_in
add wave -noupdate -group EXME1 /system_tb/DUT/CPU/DP1/exme/Jalr_out
add wave -noupdate -group EXME1 /system_tb/DUT/CPU/DP1/exme/Branch_in
add wave -noupdate -group EXME1 /system_tb/DUT/CPU/DP1/exme/Branch_out
add wave -noupdate -group EXME1 /system_tb/DUT/CPU/DP1/exme/Branch_Taken_in
add wave -noupdate -group EXME1 /system_tb/DUT/CPU/DP1/exme/Branch_Taken_out
add wave -noupdate -group EXME1 /system_tb/DUT/CPU/DP1/exme/br_target_in
add wave -noupdate -group EXME1 /system_tb/DUT/CPU/DP1/exme/br_target_out
add wave -noupdate -group EXME1 /system_tb/DUT/CPU/DP1/exme/jal_target_in
add wave -noupdate -group EXME1 /system_tb/DUT/CPU/DP1/exme/jal_target_out
add wave -noupdate -group EXME1 /system_tb/DUT/CPU/DP1/exme/jalr_target_in
add wave -noupdate -group EXME1 /system_tb/DUT/CPU/DP1/exme/jalr_target_out
add wave -noupdate -group IDEX1 /system_tb/DUT/CPU/DP1/idex/enable
add wave -noupdate -group IDEX1 /system_tb/DUT/CPU/DP1/idex/flush
add wave -noupdate -group IDEX1 /system_tb/DUT/CPU/DP1/idex/halt_in
add wave -noupdate -group IDEX1 /system_tb/DUT/CPU/DP1/idex/halt_out
add wave -noupdate -group IDEX1 /system_tb/DUT/CPU/DP1/idex/pc_in
add wave -noupdate -group IDEX1 /system_tb/DUT/CPU/DP1/idex/pc_out
add wave -noupdate -group IDEX1 /system_tb/DUT/CPU/DP1/idex/instr_in
add wave -noupdate -group IDEX1 /system_tb/DUT/CPU/DP1/idex/instr_out
add wave -noupdate -group IDEX1 /system_tb/DUT/CPU/DP1/idex/rdat1_in
add wave -noupdate -group IDEX1 /system_tb/DUT/CPU/DP1/idex/rdat1_out
add wave -noupdate -group IDEX1 /system_tb/DUT/CPU/DP1/idex/rdat2_in
add wave -noupdate -group IDEX1 /system_tb/DUT/CPU/DP1/idex/rdat2_out
add wave -noupdate -group IDEX1 /system_tb/DUT/CPU/DP1/idex/rd_in
add wave -noupdate -group IDEX1 /system_tb/DUT/CPU/DP1/idex/rd_out
add wave -noupdate -group IDEX1 /system_tb/DUT/CPU/DP1/idex/rs1_in
add wave -noupdate -group IDEX1 /system_tb/DUT/CPU/DP1/idex/rs1_out
add wave -noupdate -group IDEX1 /system_tb/DUT/CPU/DP1/idex/rs2_in
add wave -noupdate -group IDEX1 /system_tb/DUT/CPU/DP1/idex/rs2_out
add wave -noupdate -group IDEX1 /system_tb/DUT/CPU/DP1/idex/imm_in
add wave -noupdate -group IDEX1 /system_tb/DUT/CPU/DP1/idex/imm_out
add wave -noupdate -group IDEX1 /system_tb/DUT/CPU/DP1/idex/RegWrite_in
add wave -noupdate -group IDEX1 /system_tb/DUT/CPU/DP1/idex/RegWrite_out
add wave -noupdate -group IDEX1 /system_tb/DUT/CPU/DP1/idex/MemToReg_in
add wave -noupdate -group IDEX1 /system_tb/DUT/CPU/DP1/idex/MemToReg_out
add wave -noupdate -group IDEX1 /system_tb/DUT/CPU/DP1/idex/MemRead_in
add wave -noupdate -group IDEX1 /system_tb/DUT/CPU/DP1/idex/MemRead_out
add wave -noupdate -group IDEX1 /system_tb/DUT/CPU/DP1/idex/MemWrite_in
add wave -noupdate -group IDEX1 /system_tb/DUT/CPU/DP1/idex/MemWrite_out
add wave -noupdate -group IDEX1 /system_tb/DUT/CPU/DP1/idex/PcToReg_in
add wave -noupdate -group IDEX1 /system_tb/DUT/CPU/DP1/idex/PcToReg_out
add wave -noupdate -group IDEX1 /system_tb/DUT/CPU/DP1/idex/Jump_in
add wave -noupdate -group IDEX1 /system_tb/DUT/CPU/DP1/idex/Jump_out
add wave -noupdate -group IDEX1 /system_tb/DUT/CPU/DP1/idex/Jalr_in
add wave -noupdate -group IDEX1 /system_tb/DUT/CPU/DP1/idex/Jalr_out
add wave -noupdate -group IDEX1 /system_tb/DUT/CPU/DP1/idex/Branch_in
add wave -noupdate -group IDEX1 /system_tb/DUT/CPU/DP1/idex/Branch_out
add wave -noupdate -group IDEX1 /system_tb/DUT/CPU/DP1/idex/Datomic_in
add wave -noupdate -group IDEX1 /system_tb/DUT/CPU/DP1/idex/Datomic_out
add wave -noupdate -group IDEX1 /system_tb/DUT/CPU/DP1/idex/ALUOp_in
add wave -noupdate -group IDEX1 /system_tb/DUT/CPU/DP1/idex/ALUOp_out
add wave -noupdate -group IDEX1 /system_tb/DUT/CPU/DP1/idex/FlagSel_in
add wave -noupdate -group IDEX1 /system_tb/DUT/CPU/DP1/idex/FlagSel_out
add wave -noupdate -group IDEX1 /system_tb/DUT/CPU/DP1/idex/ALUSrcA_in
add wave -noupdate -group IDEX1 /system_tb/DUT/CPU/DP1/idex/ALUSrcA_out
add wave -noupdate -group IDEX1 /system_tb/DUT/CPU/DP1/idex/ALUSrcB_in
add wave -noupdate -group IDEX1 /system_tb/DUT/CPU/DP1/idex/ALUSrcB_out
add wave -noupdate -group IDEX1 /system_tb/DUT/CPU/DP1/idex/br_target_in
add wave -noupdate -group IDEX1 /system_tb/DUT/CPU/DP1/idex/br_target_out
add wave -noupdate -group IDEX1 /system_tb/DUT/CPU/DP1/idex/jal_target_in
add wave -noupdate -group IDEX1 /system_tb/DUT/CPU/DP1/idex/jal_target_out
add wave -noupdate -group IDEX1 /system_tb/DUT/CPU/DP1/idex/jalr_target_in
add wave -noupdate -group IDEX1 /system_tb/DUT/CPU/DP1/idex/jalr_target_out
add wave -noupdate -group IFID1 /system_tb/DUT/CPU/DP1/ifid/enable
add wave -noupdate -group IFID1 /system_tb/DUT/CPU/DP1/ifid/flush
add wave -noupdate -group IFID1 /system_tb/DUT/CPU/DP1/ifid/halt_in
add wave -noupdate -group IFID1 /system_tb/DUT/CPU/DP1/ifid/halt_out
add wave -noupdate -group IFID1 /system_tb/DUT/CPU/DP1/ifid/instr_in
add wave -noupdate -group IFID1 /system_tb/DUT/CPU/DP1/ifid/instr_out
add wave -noupdate -group IFID1 /system_tb/DUT/CPU/DP1/ifid/pc_in
add wave -noupdate -group IFID1 /system_tb/DUT/CPU/DP1/ifid/pc_out
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {867921 ps} 0}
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
WaveRestoreZoom {0 ps} {11447418 ps}
