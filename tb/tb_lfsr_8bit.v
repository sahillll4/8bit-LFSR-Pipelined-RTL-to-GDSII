`timescale 1ns/1ps
// ============================================================
// Testbench: 8-Bit Pipelined LFSR
// Author: Sahil Lahane
// ============================================================

module tb_lfsr_8bit;

// ===============================
// Testbench signals
// ===============================
reg        clk;
reg        rst_n;
reg        enable;
reg        load_seed;
reg  [7:0] seed;
wire [7:0] lfsr_out;

// ===============================
// Instantiate DUT
// ===============================
lfsr_8bit dut (
    .clk      (clk),
    .rst_n    (rst_n),
    .enable   (enable),
    .load_seed(load_seed),
    .seed     (seed),
    .lfsr_out (lfsr_out)
);

// ===============================
// Clock generation (10 ns period)
// ===============================
always #5 clk = ~clk;

// ===============================
// Test sequence
// ===============================
initial begin
    // Initialize signals
    clk       = 0;
    rst_n     = 0;
    enable    = 0;
    load_seed = 0;
    seed      = 8'hA5;

    // Apply synchronous reset
    #10;
    rst_n = 1;

    // Load seed
    #10;
    load_seed = 1;
    enable    = 1;
    #10;
    load_seed = 0;

    // Run LFSR for several cycles
    repeat (15) begin
        #10;
    end

    // Disable LFSR (hold state)
    enable = 0;
    #30;

    // Re-enable LFSR
    enable = 1;
    #50;

    $finish;
end

// ===============================
// Monitor output
// ===============================
initial begin
    $monitor("Time=%0t | rst_n=%b | enable=%b | load_seed=%b | seed=%h | lfsr_out=%h",
             $time, rst_n, enable, load_seed, seed, lfsr_out);
end

// Optional: VCD dump for waveform viewing
initial begin
    $dumpfile("lfsr_8bit.vcd");
    $dumpvars(0, tb_lfsr_8bit);
end

endmodule
