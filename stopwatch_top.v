module stopwatch_top (
    input wire clk,
    input wire rst_n,     // active-low
    input wire start,
    input wire stop,
    input wire reset,
    output wire [7:0] minutes,
    output wire [5:0] seconds,
    output wire [1:0] status 
);

    // Internal "nets" (wires) to connect the modules
    wire run_en;       // Driven by FSM, enables seconds counter
    wire sec_ovfl;     // Driven by seconds, enables minutes counter

    // 1. Instantiate the Control FSM
    // This translates start/stop into a 'run_en' signal
    control_fsm u_fsm (
        .clk        (clk),
        .rst_n      (rst_n),
        .start      (start),
        .stop       (stop),
        .reset      (reset),
        .status     (status),
        .run_enable (run_en)
    );

    // 2. Instantiate the Seconds Counter
    // Increments when run_en is high; sends a pulse at 59
    seconds_counter u_sec (
        .clk        (clk),
        .rst_n      (rst_n),
        .en         (run_en),
        .sync_reset (reset),    // Requirement #5: Reset clears time 
        .count      (seconds),
        .roll_over  (sec_ovfl)
    );

    // 3. Instantiate the Minutes Counter
    // Only increments when the seconds counter 'rolls over'
    minutes_counter u_min (
        .clk        (clk),
        .rst_n      (rst_n),
        .en         (sec_ovfl), // Minutes enabled by seconds overflow
        .sync_reset (reset),    // Requirement #5: Reset clears time 
        .count      (minutes)
    );

endmodule