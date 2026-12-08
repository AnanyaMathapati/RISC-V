
module vsdbabysoc (
   output wire real OUT,
   input wire reset,
   input wire VCO_IN,
   input wire ENb_CP,
   input wire ENb_VCO,
   input wire REF,
   input wire [1:0] div_sel,
   input real VREFH,
   input real VREFL
);

   wire pll_clk;
   wire core_clk;
   wire [9:0] RV_TO_DAC;

   avsdpll pll (
      .CLK(pll_clk),
      .VCO_IN(VCO_IN),
      .ENb_CP(ENb_CP),
      .ENb_VCO(ENb_VCO),
      .REF(REF)
   );

   clock_divider divider (
      .pll_clk(pll_clk),
      .reset(reset),
      .div_sel(div_sel),
      .core_clk(core_clk)
   );

   rvmyth core (
      .OUT(RV_TO_DAC),
      .CLK(core_clk),
      .reset(reset)
   );

   avsddac dac (
      .OUT(OUT),
      .D(RV_TO_DAC),
      .VREFH(VREFH),
      .VREFL(VREFL)
   );

endmodule
