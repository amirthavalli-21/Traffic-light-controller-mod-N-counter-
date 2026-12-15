`timescale 1ns/1ps
module tb_mod_n_counter;
    localparam N = 5;
    reg clk = 0, rst_n = 0, clr = 0, en = 0;
    wire [2:0] count;
    wire tc;
    integer errors = 0;
    integer i;

    mod_n_counter #(.N(N)) dut (.clk(clk), .rst_n(rst_n), .clr(clr),
                                .en(en), .count(count), .tc(tc));

    always #5 clk = ~clk;

    task check(input [2:0] expected);
        begin
            if (count !== expected) begin
                $display("FAIL t=%0t: count=%0d expected=%0d", $time, count, expected);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        #12 rst_n = 1;
        @(negedge clk); check(0);

        // Hold when disabled
        repeat (3) @(negedge clk);
        check(0);

        // Count and wrap over 2 full periods
        en = 1;
        for (i = 1; i <= 2*N; i = i + 1) begin
            @(negedge clk);
            check(i % N);
        end

        // tc high exactly when count == N-1
        @(negedge clk);
        while (count !== N-1) @(negedge clk);
        if (tc !== 1'b1) begin
            $display("FAIL: tc not high at N-1");
            errors = errors + 1;
        end

        // Sync clear
        clr = 1; @(negedge clk); clr = 0;
        check(0);

        // Hold again when disabled
        en = 0; @(negedge clk); @(negedge clk);
        check(0);

        if (errors == 0) $display("PASS: tb_mod_n_counter");
        else             $display("FAIL: %0d errors", errors);
        $finish;
    end
endmodule
