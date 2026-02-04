module seconds_counter (
    input wire clk,
    input wire rst_n,      // Asynchronous active-low reset
    input wire en,         // Enable signal from FSM
    input wire sync_reset, // Synchronous reset from top-level
    output reg [5:0] count, // 6-bit output (0-59)
    output wire roll_over  // Carry-out pulse
);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            count <= 6'd0;
        end else if (sync_reset) begin
            count <= 6'd0;
        end else if (en) begin
            if (count == 6'd59)
                count <= 6'd0;
            else
                count <= count + 1'b1;
        end
    end

    // Combinational pulse: high exactly when count is 59 and enabled
    assign roll_over = (en && (count == 6'd59));

endmodule