`timescale 1ns/1ps

module tb_stopwatch;
    reg clk;
    reg rst_n;
    reg start;
    reg stop;
    reg reset;
    wire [7:0] minutes;
    wire [5:0] seconds;
    wire [1:0] status;

    // Instantiate Top Module
    stopwatch_top uut (
        .clk(clk),
        .rst_n(rst_n),
        .start(start),
        .stop(stop),
        .reset(reset),
        .minutes(minutes),
        .seconds(seconds),
        .status(status)
    );

    // Clock Generation (10ns period = 100MHz)
    always #5 clk = ~clk;

    initial begin
        // Initialize
        clk = 0;
        rst_n = 0;
        start = 0;
        stop = 0;
        reset = 0;

        // Reset Sequence
        #20 rst_n = 1;
        
        // Start Stopwatch
        #20 start = 1;
        #10 start = 0;

        // Let it run for some time
        #1000;

        // Stop/Pause
        #20 stop = 1;
        #10 stop = 0;

        // Reset
        #50 reset = 1;
        #10 reset = 0;

        #100 $finish;
    end

    initial begin
        $dumpfile("waveform.vcd");
        $dumpvars(0, tb_stopwatch);
    end
endmodule