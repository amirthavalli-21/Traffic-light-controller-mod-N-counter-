// Four-state Moore traffic-light controller for a two-road intersection.
// Uses mod_n_counter as the phase timer.
module traffic_light_controller #(
    parameter G_TIME = 8,   // green duration in clock ticks
    parameter Y_TIME = 3    // yellow duration in clock ticks
) (
    input  wire clk,
    input  wire rst_n,
    output reg  ns_red, ns_yellow, ns_green,
    output reg  ew_red, ew_yellow, ew_green
);

    localparam MAXT = (G_TIME > Y_TIME) ? G_TIME : Y_TIME;
    localparam CW   = (MAXT > 1) ? $clog2(MAXT) : 1;

    localparam [1:0] S_NS_G = 2'd0,
                     S_NS_Y = 2'd1,
                     S_EW_G = 2'd2,
                     S_EW_Y = 2'd3;

    reg  [1:0]    state, next_state;
    wire [CW-1:0] count;
    wire          done;
    wire          tc_unused;

    // Duration of the current phase
    wire is_green = (state == S_NS_G) || (state == S_EW_G);
    wire [31:0] duration = is_green ? G_TIME : Y_TIME;

    assign done = ({{(32-CW){1'b0}}, count} == duration - 1);

    // Phase timer: free-running mod-N counter, cleared at each phase change
    mod_n_counter #(.N(MAXT)) u_timer (
        .clk   (clk),
        .rst_n (rst_n),
        .clr   (done),
        .en    (1'b1),
        .count (count),
        .tc    (tc_unused)
    );

    // State register
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) state <= S_NS_G;
        else        state <= next_state;
    end

    // Next-state logic
    always @(*) begin
        next_state = state;
        if (done) begin
            case (state)
                S_NS_G:  next_state = S_NS_Y;
                S_NS_Y:  next_state = S_EW_G;
                S_EW_G:  next_state = S_EW_Y;
                S_EW_Y:  next_state = S_NS_G;
                default: next_state = S_NS_G;
            endcase
        end
    end

    // Moore outputs
    always @(*) begin
        {ns_red, ns_yellow, ns_green} = 3'b100;
        {ew_red, ew_yellow, ew_green} = 3'b100;
        case (state)
            S_NS_G: {ns_red, ns_yellow, ns_green} = 3'b001;
            S_NS_Y: {ns_red, ns_yellow, ns_green} = 3'b010;
            S_EW_G: {ew_red, ew_yellow, ew_green} = 3'b001;
            S_EW_Y: {ew_red, ew_yellow, ew_green} = 3'b010;
            default: ;
        endcase
    end

endmodule
