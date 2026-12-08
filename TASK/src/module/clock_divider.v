
module clock_divider (
    input  wire       pll_clk,
    input  wire       reset,
    input  wire [1:0] div_sel,
    output wire       core_clk
);

    reg       div2_clk;
    reg       div4_clk;
    reg       div4_count;
    reg [1:0] mode_reg;

    // Capture clock selection only during reset.
    // Selection must remain stable while the core runs.
    always @(posedge pll_clk) begin
        if (reset)
            mode_reg <= div_sel;
    end

    // Generate divide-by-2 and divide-by-4 clocks.
    always @(posedge pll_clk or posedge reset) begin
        if (reset) begin
            div2_clk   <= 1'b0;
            div4_clk   <= 1'b0;
            div4_count <= 1'b0;
        end
        else begin
            // Divide-by-2
            div2_clk <= ~div2_clk;

            // Divide-by-4
            if (div4_count == 1'b1) begin
                div4_count <= 1'b0;
                div4_clk   <= ~div4_clk;
            end
            else begin
                div4_count <= 1'b1;
            end
        end
    end

    // Select the required clock.
    assign core_clk =
        (mode_reg == 2'b00) ? pll_clk  :
        (mode_reg == 2'b01) ? div2_clk :
        (mode_reg == 2'b10) ? div4_clk :
                              1'b0;

endmodule
