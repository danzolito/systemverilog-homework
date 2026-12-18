//----------------------------------------------------------------------------
// Task
//----------------------------------------------------------------------------

module formula_1_impl_2_fsm
(
    input               clk,
    input               rst,

    input               arg_vld,
    input        [31:0] a,
    input        [31:0] b,
    input        [31:0] c,

    output logic        res_vld,
    output logic [31:0] res,

    // isqrt interface

    output logic        isqrt_1_x_vld,
    output logic [31:0] isqrt_1_x,

    input               isqrt_1_y_vld,
    input        [15:0] isqrt_1_y,

    output logic        isqrt_2_x_vld,
    output logic [31:0] isqrt_2_x,

    input               isqrt_2_y_vld,
    input        [15:0] isqrt_2_y
);

    // Task:
    // Implement a module that calculates the formula from the `formula_1_fn.svh` file
    // using two instances of the isqrt module in parallel.
    //
    // Design the FSM to calculate an answer and provide the correct `res` value
    //
    // You can read the discussion of this problem
    // in the article by Yuri Panchul published in
    // FPGA-Systems Magazine :: FSM :: Issue ALFA (state_0)
    // You can download this issue from https://fpga-systems.org/fsm#state_0

    enum logic [1:0] {
        IDLE,
        WAIT_AB,
        WAIT_C
    } state;

    logic start_ab, start_c;

    logic [16:0] addend;
    logic [17:0] sum;

    assign start_ab = !rst && (state == IDLE) && arg_vld;

    assign start_c  = !rst && (state == WAIT_AB)
                    && isqrt_1_y_vld && isqrt_2_y_vld;

    assign isqrt_1_x_vld = start_ab || start_c;
    assign isqrt_1_x     = (state == IDLE) ? a : res;

    assign isqrt_2_x_vld = start_ab;
    assign isqrt_2_x     = b;

    assign addend = (state == WAIT_AB)
                  ? {1'b0, isqrt_2_y}
                  : res[16:0];

    assign sum = {2'b0, isqrt_1_y} + {1'b0, addend};

    always_ff @(posedge clk) begin
        if (rst) begin
            state   <= IDLE;
            res_vld <= 1'b0;
            res     <= '0;
        end
        else begin
            res_vld <= 1'b0;

            case (state)

                IDLE: begin
                    if (start_ab) begin
                        res   <= c;
                        state <= WAIT_AB;
                    end
                end

                WAIT_AB: begin
                    if (start_c) begin
                        res   <= {14'b0, sum};
                        state <= WAIT_C;
                    end
                end

                WAIT_C: begin
                    if (isqrt_1_y_vld) begin
                        res     <= {14'b0, sum};
                        res_vld <= 1'b1;
                        state   <= IDLE;
                    end
                end

                default: state <= IDLE;

            endcase
        end
    end


endmodule
