`timescale 1ns/1ps
module tb_traffic_light_controller;
    localparam G = 4, Y = 2;
    reg clk = 0, rst_n = 0;
    wire ns_r, ns_y, ns_g, ew_r, ew_y, ew_g;
    integer errors = 0;
    integer cycles = 0;
    integer ns_green_run = 0;
    integer first_run = -1;

    traffic_light_controller #(.G_TIME(G), .Y_TIME(Y)) dut (
        .clk(clk), .rst_n(rst_n),
        .ns_red(ns_r), .ns_yellow(ns_y), .ns_green(ns_g),
        .ew_red(ew_r), .ew_yellow(ew_y), .ew_green(ew_g));

    always #5 clk = ~clk;

    // Safety checks every cycle
    always @(posedge clk) if (rst_n) begin
        cycles = cycles + 1;
        if (ns_g && ew_g) begin
            $display("FAIL t=%0t: both roads green", $time);
            errors = errors + 1;
        end
        if ((ns_r + ns_y + ns_g) !== 1 || (ew_r + ew_y + ew_g) !== 1) begin
            $display("FAIL t=%0t: not exactly one lamp per road", $time);
            errors = errors + 1;
        end
    end

    // Measure length of the first NS green run
    reg ns_g_prev = 0;
    always @(posedge clk) if (rst_n) begin
        if (ns_g) ns_green_run = ns_green_run + 1;
        if (ns_g_prev && !ns_g && first_run < 0) first_run = ns_green_run;
        ns_g_prev = ns_g;
    end

    initial begin
        #22 rst_n = 1;
        repeat (10*(G+Y)) @(posedge clk);
        if (first_run !== G) begin
            $display("FAIL: NS green lasted %0d cycles, expected %0d", first_run, G);
            errors = errors + 1;
        end
        if (errors == 0) $display("PASS: tb_traffic_light_controller");
        else             $display("FAIL: %0d errors", errors);
        $finish;
    end

    initial begin
        $dumpfile("traffic.vcd");
        $dumpvars(0, tb_traffic_light_controller);
    end
endmodule
