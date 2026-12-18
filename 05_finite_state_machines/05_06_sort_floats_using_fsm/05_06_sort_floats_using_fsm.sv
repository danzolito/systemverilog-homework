//----------------------------------------------------------------------------
// Task
//----------------------------------------------------------------------------

module sort_floats_using_fsm (
    input                          clk,
    input                          rst,

    input                          valid_in,
    input        [0:2][FLEN - 1:0] unsorted,

    output logic                   valid_out,
    output logic [0:2][FLEN - 1:0] sorted,
    output logic                   err,
    output                         busy,

    // f_less_or_equal interface
    output logic      [FLEN - 1:0] f_le_a,
    output logic      [FLEN - 1:0] f_le_b,
    input                          f_le_res,
    input                          f_le_err
);

    // Task:
    // Implement a module that accepts three Floating-Point numbers and outputs them in the increasing order using FSM.
    //
    // Requirements:
    // The solution must have latency equal to the three clock cycles.
    // The solution should use the inputs and outputs to the single "f_less_or_equal" module.
    // The solution should NOT create instances of any modules.
    //
    // Notes:
    // res0 must be less or equal to the res1
    // res1 must be less or equal to the res1
    //
    // The FLEN parameter is defined in the "import/preprocessed/cvw/config-shared.vh" file
    // and usually equal to the bit width of the double-precision floating-point number, FP64, 64 bits.

    enum logic [1:0] {
        IDLE,
        CMP_AB,
        CMP_C,
        CMP_LAST
    } state;

    logic [FLEN - 1:0] lo, hi;
    logic err_q;

    assign busy = (state != IDLE);

    assign f_le_a = sorted[0];
    assign f_le_b = sorted[1];

    assign lo = f_le_res ? f_le_a : f_le_b;
    assign hi = f_le_res ? f_le_b : f_le_a;

    always_ff @(posedge clk) begin
        if (rst) begin
            state     <= IDLE;
            valid_out <= 1'b0;
            err_q     <= 1'b0;
            err       <= 1'b0;
        end
        else begin
            valid_out <= (state == CMP_LAST);
            err       <= (state == CMP_LAST)
                      && (err_q || f_le_err);

            case (state)

                IDLE: begin
                    if (valid_in) begin
                        sorted <= unsorted;
                        state  <= CMP_AB;
                    end
                end

                CMP_AB: begin
                    sorted <= {hi, sorted[2], lo};
                    err_q  <= f_le_err;
                    state  <= CMP_C;
                end

                CMP_C: begin
                    sorted <= {sorted[2], lo, hi};
                    err_q  <= err_q || f_le_err;
                    state  <= CMP_LAST;
                end

                CMP_LAST: begin
                    sorted <= {lo, hi, sorted[2]};
                    state  <= IDLE;
                end

                default: state <= IDLE;

            endcase
        end
    end

endmodule
