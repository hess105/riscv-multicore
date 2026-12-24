/*
  Gray Dufilho

  L1 instruction cache: direct mapped, 16 one-word blocks.
  A hit answers in the same cycle. A miss requests the word and fills the line.
*/
`include "datapath_cache_if.vh"
`include "caches_if.vh"
`include "cpu_types_pkg.vh"

module icache (
  input logic CLK, nRST,
  datapath_cache_if.cache dcif,
  caches_if.icache cif
);
  import cpu_types_pkg::*;

  localparam LINES = 2 ** IIDX_W;

  icache_frame cache_mem [LINES];
  icache_frame line;
  icachef_t    addr;
  logic        fetching, fill;

  assign addr = icachef_t'(dcif.imemaddr);
  assign line = cache_mem[addr.idx];

  assign dcif.ihit     = dcif.imemREN && line.valid && (line.tag == addr.tag);
  assign dcif.imemload = line.data;

  assign cif.iREN  = fetching;
  assign cif.iaddr = dcif.imemaddr;
  assign fill      = fetching && !cif.iwait;

  always_ff @(posedge CLK, negedge nRST) begin
    if (!nRST) begin
      fetching <= 1'b0;
      for (int i = 0; i < LINES; i++) cache_mem[i] <= '0;
    end else begin
      if (fill)                               fetching <= 1'b0;
      else if (dcif.imemREN && !dcif.ihit)    fetching <= 1'b1;

      if (fill) cache_mem[addr.idx] <= '{valid: 1'b1, tag: addr.tag, data: cif.iload};
    end
  end

endmodule
