//----------------------------------------------------------------------------
// Task
//----------------------------------------------------------------------------

module gearbox_1_to_2
# (
    parameter width = 8
)
(
    input                    clk,
    input                    rst,

    input                    up_vld,    // upstream
    input  [    width - 1:0] up_data,

    output                   down_vld,  // downstream
    output [2 * width - 1:0] down_data
);
    // Task:
    // Implement a module that transforms a stream of data
    // from 'width' to the 2*'width' data width.
    //
    // The module should be capable to accept new data at each
    // clock cycle and produce concatenated 'down_data'
    // at each second clock cycle.
    //
    // The module should work properly with reset 'rst'
    // and valid 'vld' signals

    logic               half_vld;
    logic [width - 1:0] half;

    always_ff @ (posedge clk or posedge rst)
        if (rst)
        half_vld <= '0;
        else if (up_vld)
        half_vld <= ~ half_vld;

    always_ff @ (posedge clk)
        if (up_vld & ~ half_vld)
        half <= up_data;

    assign down_vld  = half_vld & up_vld;
    assign down_data = { half, up_data };


endmodule
