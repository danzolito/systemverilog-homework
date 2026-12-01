//----------------------------------------------------------------------------
// Task
//----------------------------------------------------------------------------

module conv_first_to_last_no_ready
# (
    parameter width = 8
)
(
    input                clock,
    input                reset,

    input                up_valid,
    input                up_first,
    input  [width - 1:0] up_data,

    output               down_valid,
    output               down_last,
    output [width - 1:0] down_data
);
    // Task:
    // Implement a module that converts 'first' input status signal
    // to the 'last' output status signal.
    //
    // See README for full description of the task with timing diagram.

    logic               have_prev;
    logic [width - 1:0] prev_data;

    always_ff @(posedge clock) begin
        if (reset) begin
            have_prev <= 1'b0;
        end
        else if (up_valid) begin
            have_prev <= 1'b1;
            prev_data <= up_data;
        end
    end

    assign down_valid = have_prev & up_valid;
    assign down_data  = prev_data;
    assign down_last  = up_first;

endmodule
