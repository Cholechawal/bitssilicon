#include <iostream>
#include <iomanip>
#include "Vstopwatch_top.h"
#include "verilated.h"

int main(int argc, char** argv) {
    Verilated::commandArgs(argc, argv);
    Vstopwatch_top* top = new Vstopwatch_top;

    // Initialize state
    top->clk = 0;
    top->rst_n = 0;
    top->start = 0;
    top->stop = 0;
    top->reset = 0;

    for (int i = 0; i < 2000; i++) {
        if (i > 10) top->rst_n = 1;  // Release reset
        if (i == 20) top->start = 1; // Press start
        if (i == 22) top->start = 0; // Release start

        // Toggle clock
        top->clk = !top->clk;
        top->eval();

        // Print MM:SS on rising edge
        if (top->clk && top->rst_n) {
            printf("%02d:%02d | State: %d\n", top->minutes, top->seconds, top->status);
        }
    }

    delete top;
    return 0;
}