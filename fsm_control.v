module control_fsm (
    input wire clk,
    input wire rst_n,     // Asynchronous active-low reset
    input wire start,     // Single-cycle synchronous
    input wire stop,      // Single-cycle synchronous 
    input wire reset,     // Single-cycle synchronous
    output wire [1:0] status, // 00-IDLE, 01-RUNNING, 10-PAUSED
    output wire run_enable    // High when in RUNNING state
);

    // State Encoding using localparam for scope isolation
    localparam IDLE    = 2'b00;
    localparam RUNNING = 2'b01;
    localparam PAUSED  = 2'b10;

    reg [1:0] state_reg, state_next;

    // 1. State Register: Sequential Logic (Memory)
    always @(posedge clk or negedge rst_n) 
    begin
        if (!rst_n) 
            state_reg <= IDLE; // 
        else 
            state_reg <= state_next;
    end

    always @(*) 
    begin
        // Default assignment to prevent Latches
        state_next = state_reg;

        case (state_reg)
            IDLE: 
            begin
                if (start) state_next = RUNNING;
            end
            
            RUNNING: 
            begin
                if (stop) state_next = PAUSED;
            end
            
            PAUSED: 
            begin
                if (start) state_next = RUNNING;
            end
            
            default: state_next = IDLE;
        endcase

        // Synchronous reset has priority and returns FSM to IDLE 
        if (reset) 
        begin
            state_next = IDLE;
        end
    end

    // 3. Output Logic
    // status mirrors the internal state for observability
    assign status = state_reg;
    
    // Counting only occurs when FSM is explicitly in RUNNING
    assign run_enable = (state_reg == RUNNING);

endmodule