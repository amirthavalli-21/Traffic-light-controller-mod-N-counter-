// Parameterized mod-N counter: counts 0..N-1 then wraps.
module mod_n_counter #(
    parameter N = 10,
    parameter W = (N > 1) ? $clog2(N) : 1
) (
    input  wire         clk,
    input  wire         rst_n,   // async, active low
    input  wire         clr,     // sync clear (priority over en)
    input  wire         en,
    output reg  [W-1:0] count,
    output wire         tc       // terminal count
);

    assign tc = en && (count == N - 1);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            count <= {W{1'b0}};
        else if (clr)
            count <= {W{1'b0}};
        else if (en) begin
            if (count == N - 1)
                count <= {W{1'b0}};
            else
                count <= count + 1'b1;
        end
    end

endmodule
