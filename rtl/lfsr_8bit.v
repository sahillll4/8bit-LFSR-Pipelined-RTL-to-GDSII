// ============================================================
// 8-Bit Pipelined Linear Feedback Shift Register (LFSR)
// Feedback Polynomial: x^8 + x^6 + x^5 + x^4 + 1
// Author: Sahil Lahane
// ============================================================

module lfsr_8bit (
    input  wire       clk,
    input  wire       rst_n,      // Active-low synchronous reset
    input  wire       enable,
    input  wire       load_seed,
    input  wire [7:0] seed,
    output reg  [7:0] lfsr_out
);

// ===============================
// Stage 0 registers (input stage)
// ===============================
reg        enable_s0;
reg        load_seed_s0;
reg  [7:0] seed_s0;

// ===============================
// Stage 1 registers (feedback)
// ===============================
reg  [7:0] lfsr_s1;
reg        feedback_s1;
reg        enable_s1;

// ===============================
// Stage 0: Register inputs
// ===============================
always @(posedge clk) begin
    if (!rst_n) begin
        enable_s0    <= 1'b0;
        load_seed_s0 <= 1'b0;
        seed_s0      <= 8'h01;
    end else begin
        enable_s0    <= enable;
        load_seed_s0 <= load_seed;
        seed_s0      <= seed;
    end
end

// ===============================
// Stage 1: Feedback calculation
// Polynomial: x^8 + x^6 + x^5 + x^4 + 1
// Taps: bits [7], [5], [4], [3]
// ===============================
always @(posedge clk) begin
    if (!rst_n) begin
        lfsr_s1     <= 8'h01;
        feedback_s1 <= 1'b0;
        enable_s1   <= 1'b0;
    end else if (load_seed_s0) begin
        lfsr_s1     <= seed_s0;
        feedback_s1 <= 1'b0;
        enable_s1   <= enable_s0;
    end else if (enable_s0) begin
        lfsr_s1     <= lfsr_out;
        feedback_s1 <= lfsr_out[7] ^ lfsr_out[5] ^ lfsr_out[4] ^ lfsr_out[3];
        enable_s1   <= 1'b1;
    end else begin
        enable_s1   <= 1'b0;
    end
end

// ===============================
// Stage 2: Shift + Output register
// ===============================
always @(posedge clk) begin
    if (!rst_n) begin
        lfsr_out <= 8'h01;
    end else if (enable_s1) begin
        lfsr_out <= {lfsr_s1[6:0], feedback_s1};
    end else begin
        lfsr_out <= lfsr_out;  // hold
    end
end

endmodule
