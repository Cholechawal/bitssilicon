module minutes_counter (
    input wire clk,
    input wire rst_n,      // Asynchronous active-low reset
    input wire en,         // High for one cycle when seconds hit 59
    input wire sync_reset, // Synchronous reset from top-level
    output reg [7:0] count // 8-bit output for 0-99 range
);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            count <= 8'd0;
        end else if (sync_reset) begin
            count <= 8'd0;
        end else if (en) begin
            if (count == 8'd99)
                count <= 8'd0;
            else
                count <= count + 1'b1;
        end
    end

endmodule