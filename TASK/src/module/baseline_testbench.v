
`timescale 1ns / 1ps

`include "vsdbabysoc_baseline.v"
`include "avsddac.v"
`include "avsdpll.v"
`include "rvmyth.v"
`include "clk_gate.v"

module baseline_testbench;

    reg reset;
    reg VCO_IN;
    reg ENb_CP;
    reg ENb_VCO;
    reg REF;
    reg VREFH;

    wire OUT;

    vsdbabysoc uut (
        .OUT(OUT),
        .reset(reset),
        .VCO_IN(VCO_IN),
        .ENb_CP(ENb_CP),
        .ENb_VCO(ENb_VCO),
        .REF(REF),
        .VREFH(VREFH)
    );

    // Reference clock: 200 ns period
    initial begin
        REF = 0;
        forever #100 REF = ~REF;
    end

    // VCO input
    initial begin
        VCO_IN = 0;
        forever #(83.33/2) VCO_IN = ~VCO_IN;
    end

    // Baseline simulation
    initial begin
        reset = 1;
        VREFH = 1'b1;
        ENb_CP = 0;
        ENb_VCO = 0;

        #1 ENb_VCO = 1;
        #199 reset = 0;

        #60000;
        $finish;
    end

    // Capture baseline waveform
    initial begin
        $dumpfile("baseline_sim.vcd");
        $dumpvars(0, baseline_testbench);
    end

endmodule
