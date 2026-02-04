# PROJECT: DIGITAL STOPWATCH CONTROLLER
# ARCHITECTURE: HARDWARE-SOFTWARE CO-DESIGN (VERILOG + VERILATOR)

1. PURPOSE
The objective is to implement a cycle-accurate stopwatch measuring elapsed time in MM:SS format. The design utilizes a hardware-software co-design paradigm: the Verilog RTL handles all timekeeping, overflow logic, and state transitions, while the C++ software layer (via Verilator) acts as the system controller. This separation ensures that the timing-critical logic is handled by a dedicated hardware FSM, while the software provides the interface for observation and control commands.

2. COMPONENT HIERARCHY AND ORDER
The project follows a modular, top-down structural hierarchy to ensure testability and synthesis compatibility:

- stopwatch_top (Top-Level Wrapper)
    ├── control_fsm (Control Brain)
    ├── seconds_counter (Modulo-60 Base)
    └── minutes_counter (Modulo-100 Stage)



3. FILE EXPLANATIONS

- rtl/stopwatch_top.v: 
Acts as the structural netlist. It contains no behavioral logic; instead, it instantiates the sub-modules and manages the internal wiring. It bridges the FSM 'run_enable' signal to the seconds counter and the 'roll_over' pulse to the minutes counter.

- rtl/control_fsm.v: 
A synchronous Moore FSM with states IDLE, RUNNING, and PAUSED. It translates single-cycle pulses (start/stop) into a steady enable signal. It implements a priority reset mechanism to ensure the system returns to IDLE regardless of the current state.

- rtl/seconds_counter.v: 
A 6-bit synchronous up-counter. It counts from 0 to 59. When reaching 59 while enabled, it resets to 0 and generates a combinational carry-out pulse for the next stage.

- rtl/minutes_counter.v: 
An 8-bit synchronous up-counter. It increments only when it receives the carry-out pulse from the seconds counter, ensuring a precise 60:1 scaling.

- verilator_sw/main.cpp: 
The software test-harness. It instantiates the Verilated model, toggles the system clock, drives control signals to the input ports, and reads the minutes/seconds outputs for console display.

4. CHALLENGES

- Synchronous Cascading: 
A major challenge was ensuring the minutes counter only incremented once per 60 seconds. Using a ripple clock was forbidden, so I implemented a combinational 'carry-out' pulse. This pulse acts as a clock-enable for the minutes counter, keeping the entire system within a single clock domain.

- Reset Priority: 
The design had to handle two reset types: an asynchronous, active-low 'rst_n' for hardware initialization and a synchronous 'reset' for the user-facing stopwatch clear function. Managing the hierarchy within the 'always' blocks was critical to ensure 'reset' always took precedence over counting logic.

- Latch Prevention in FSM: 
Separating the FSM into sequential and combinational blocks required explicit default assignments. Failing to assign 'state_next' in every possible branch would have resulted in unwanted latches, leading to timing violations in a synthesized environment.

- Cycle-Accurate Software Interaction: 
In the Verilator environment, the software must respect the hardware's clock period. The main loop was designed to toggle the clock and call eval() for every state change, ensuring that the software-driven 'start' or 'stop' signals were held long enough for the hardware to sample them on a rising edge.