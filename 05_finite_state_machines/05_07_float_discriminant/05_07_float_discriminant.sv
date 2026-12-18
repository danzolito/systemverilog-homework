//----------------------------------------------------------------------------
// Task
//----------------------------------------------------------------------------

module float_discriminant (
    input                     clk,
    input                     rst,

    input                     arg_vld,
    input        [FLEN - 1:0] a,
    input        [FLEN - 1:0] b,
    input        [FLEN - 1:0] c,

    output logic              res_vld,
    output logic [FLEN - 1:0] res,
    output logic              res_negative,
    output logic              err,

    output logic              busy
);

    // Task:
    // Implement a module that accepts three Floating-Point numbers and outputs their discriminant.
    // The resulting value res should be calculated as a discriminant of the quadratic polynomial.
    // That is, res = b^2 - 4ac == b*b - 4*a*c
    //
    // Note:
    // If any argument is not a valid number, that is NaN or Inf, the "err" flag should be set.
    //
    // The FLEN parameter is defined in the "import/preprocessed/cvw/config-shared.vh" file
    // and usually equal to the bit width of the double-precision floating-point number, FP64, 64 bits.

    localparam logic [FLEN-1:0] FOUR = 64'h4010_0000_0000_0000;

    enum logic [2:0] {
        IDLE, MUL_4A, MUL_4AC, MUL_B2, SUB_D, BAD_INPUT
    } state;

    logic [FLEN-1:0] b_q, c_q;
    logic [FLEN-1:0] mul_a, mul_b, mul_res, sub_res;
    logic mul_start, mul_done, mul_busy, mul_error;
    logic sub_start, sub_done, sub_busy, sub_error;
    logic multiplying, pending, mul_ack, sub_ack;

    function automatic logic special(input logic [FLEN-1:0] x);
        special = &x[62:52];
    endfunction

    assign busy = (state != IDLE);
    assign multiplying = (state == MUL_4A) || (state == MUL_4AC) ||
                         (state == MUL_B2);

    assign mul_a = (state == MUL_B2) ? b_q : res;
    assign mul_b = (state == MUL_4A)  ? FOUR :
                   (state == MUL_4AC) ? c_q  : b_q;

    assign mul_start = !rst && multiplying     && !pending && !mul_busy;
    assign sub_start = !rst && (state == SUB_D) && !pending && !sub_busy;

    assign mul_ack = multiplying      && (pending || mul_start) && mul_done;
    assign sub_ack = (state == SUB_D) && (pending || sub_start) && sub_done;

    f_mult u_mul (
        .clk        (clk),
        .rst        (rst),
        .a          (mul_a),
        .b          (mul_b),
        .up_valid   (mul_start),
        .res        (mul_res),
        .down_valid (mul_done),
        .busy       (mul_busy),
        .error      (mul_error)
    );

    f_sub u_sub (
        .clk        (clk),
        .rst        (rst),
        .a          (b_q),
        .b          (res),
        .up_valid   (sub_start),
        .res        (sub_res),
        .down_valid (sub_done),
        .busy       (sub_busy),
        .error      (sub_error)
    );

    always_ff @(posedge clk) begin
        if (rst) begin
            state        <= IDLE;
            pending      <= 1'b0;
            res_vld      <= 1'b0;
            res_negative <= 1'b0;
            err          <= 1'b0;
            res          <= '0;
        end
        else begin
            res_vld      <= 1'b0;
            res_negative <= 1'b0;
            err          <= 1'b0;

            if (mul_ack || sub_ack)
                pending <= 1'b0;
            else if (mul_start || sub_start)
                pending <= 1'b1;

            if ((state == BAD_INPUT) ||
                (mul_ack && (mul_error || special(mul_res))) ||
                (sub_ack && (sub_error || special(sub_res)))) begin
                res     <= '0;
                res_vld <= 1'b1;
                err     <= 1'b1;
                state   <= IDLE;
            end
            else begin
                case (state)
                    IDLE: if (arg_vld) begin
                        res <= a;
                        b_q <= b;
                        c_q <= c;
                        if (special(a) || special(b) || special(c))
                            state <= BAD_INPUT;
                        else
                            state <= MUL_4A;
                    end

                    MUL_4A: if (mul_ack) begin
                        res   <= mul_res;
                        state <= MUL_4AC;
                    end

                    MUL_4AC: if (mul_ack) begin
                        res   <= mul_res;
                        state <= MUL_B2;
                    end

                    MUL_B2: if (mul_ack) begin
                        b_q   <= mul_res;
                        state <= SUB_D;
                    end

                    SUB_D: if (sub_ack) begin
                        res          <= sub_res;
                        res_vld      <= 1'b1;
                        res_negative <= sub_res[FLEN-1] && (|sub_res[FLEN-2:0]);
                        state        <= IDLE;
                    end

                    default: state <= IDLE;
                endcase
            end
        end
    end

endmodule
