
`timescale 1ns / 1ps

`ifdef PRE_SYNTH_SIM
   `include "vsdbabysoc.v"
   `include "avsddac.v"
   `include "avsdpll.v"
   `include "clock_divider.v"
   `include "rvmyth.v"
   `include "clk_gate.v"
`elsif POST_SYNTH_SIM
   `include "vsdbabysoc.synth.v"
   `include "avsddac.v"
   `include "avsdpll.v"
   `include "primitives.v"
   `include "sky130_fd_sc_hd.v"
`endif

module vsdbabysoc_tb;

   reg reset;
   reg VCO_IN;
   reg ENb_CP;
   reg ENb_VCO;
   reg REF;
   reg [1:0] div_sel;

   reg real VREFL;
   reg real VREFH;
   wire real OUT;

   vsdbabysoc uut (
      .OUT(OUT),
      .reset(reset),
      .VCO_IN(VCO_IN),
      .ENb_CP(ENb_CP),
      .ENb_VCO(ENb_VCO),
      .REF(REF),
      .div_sel(div_sel),
      .VREFH(VREFH),
      .VREFL(VREFL)
   );

   // Reference clock: 200 ns period
   initial begin
      REF = 1'b0;
      forever #100 REF = ~REF;
   end

   // VCO input
   initial begin
      VCO_IN = 1'b0;
      forever #(83.33/2) VCO_IN = ~VCO_IN;
   end

   // Initialize and test all divider modes
   initial begin
      reset = 1'b1;
      div_sel = 2'b00;

      VREFL = 0.0;
      VREFH = 3.3;

      ENb_CP = 1'b0;
      ENb_VCO = 1'b0;

      #1 ENb_VCO = 1'b1;

      // MODE 1: Divide by 1
      #199;
      reset = 1'b0;
      #20000;

      // MODE 2: Divide by 2
      reset = 1'b1;
      div_sel = 2'b01;
      #200;
      reset = 1'b0;
      #20000;

      // MODE 3: Divide by 4
      reset = 1'b1;
      div_sel = 2'b10;
      #200;
      reset = 1'b0;
      #20000;

      $finish;
   end

   // Capture waveforms
   initial begin
      $dumpfile("pre_synth_sim.vcd");
      $dumpvars(0, vsdbabysoc_tb);
   end

endmodule
