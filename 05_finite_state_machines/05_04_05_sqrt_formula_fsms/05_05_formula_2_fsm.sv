//----------------------------------------------------------------------------
// Task
//----------------------------------------------------------------------------

module formula_2_fsm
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

    output logic        isqrt_x_vld,
    output logic [31:0] isqrt_x,

    input               isqrt_y_vld,
    input        [15:0] isqrt_y
);
    // Task:
    // Implement a module that calculates the formula from the `formula_2_fn.svh` file
    // using only one instance of the isqrt module.
    //
    // Design the FSM to calculate answer step-by-step and provide the correct `res` value
    //
    // You can read the discussion of this problem
    // in the article by Yuri Panchul published in
    // FPGA-Systems Magazine :: FSM :: Issue ALFA (state_0)
    // You can download this issue from https://fpga-systems.org/fsm#state_0

    enum logic [1:0] {
        IDLE,
        WAIT_C,
        WAIT_B,
        WAIT_A
    } state;

    logic [31:0] addend;
    logic start, next_req;

    assign start = (state == IDLE) && arg_vld;

    assign next_req = ((state == WAIT_C) ||
                       (state == WAIT_B))
                    && isqrt_y_vld;

    assign isqrt_x_vld = !rst && (start || next_req);

    assign isqrt_x = (state == IDLE)
                   ? c
                   : addend + {16'b0, isqrt_y};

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
                    if (arg_vld) begin
                        res    <= a;
                        addend <= b;
                        state  <= WAIT_C;
                    end
                end

                WAIT_C: begin
                    if (isqrt_y_vld) begin
                        addend <= res;
                        state  <= WAIT_B;
                    end
                end

                WAIT_B: begin
                    if (isqrt_y_vld) begin
                        state <= WAIT_A;
                    end
                end

                WAIT_A: begin
                    if (isqrt_y_vld) begin
                        res     <= {16'b0, isqrt_y};
                        res_vld <= 1'b1;
                        state   <= IDLE;
                    end
                end

                default: state <= IDLE;

            endcase
        end
    end


endmodule
