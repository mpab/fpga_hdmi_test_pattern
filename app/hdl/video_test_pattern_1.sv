`timescale 1ns / 1ps
// ============================================================================
// File: video_test_pattern_1.sv
// Description: Video test pattern (colored squares)
// ============================================================================
module video_test_pattern_1 (
    input  logic                                    pixel_clk,
    input  logic                                    pixel_rst_n,  // synchronized to pixel_clk
    input  logic [                             1:0] res_sel,      // unused
    input  logic                                    h_sync,
    input  logic                                    v_sync,
    input  logic                                    beam_active,  // beam is drawing
    input  logic [video_timing_pkg::COORD_BITS-1:0] beam_x,
    input  logic [video_timing_pkg::COORD_BITS-1:0] beam_y,
    input  logic                                    frame_start,
    input  logic                                    line_start,
    output logic [           app_pkg::RGB_BITS-1:0] rgb_data      // RGB_BITS = 3 * COLOR_BITS
);
  import app_pkg::*;

  // The colored-square geometry is defined by the pattern's own 8-bit spatial
  // period. COLOR_BITS controls the channel/output width, not the pattern grid.
  localparam int PATTERN_BITS = 8;
  localparam int PAD_BITS = (app_pkg::COLOR_BITS > PATTERN_BITS)
      ? (app_pkg::COLOR_BITS - PATTERN_BITS) : 0;

  wire [app_pkg::COLOR_BITS-1:0] SX = {{PAD_BITS{1'b0}}, beam_x[PATTERN_BITS-1:0]};
  wire [app_pkg::COLOR_BITS-1:0] SY = {{PAD_BITS{1'b0}}, beam_y[PATTERN_BITS-1:0]};
  wire [app_pkg::COLOR_BITS-1:0] W = {app_pkg::COLOR_BITS{
      SX[PATTERN_BITS-1:0] == SY[PATTERN_BITS-1:0]
  }};
  wire [app_pkg::COLOR_BITS-1:0] A = {app_pkg::COLOR_BITS{
      SX[PATTERN_BITS-1:PATTERN_BITS-3] == 3'd2 &&
      SY[PATTERN_BITS-1:PATTERN_BITS-3] == 3'd2
  }};
  logic [PATTERN_BITS-3:0] low_mask;
  logic [app_pkg::COLOR_BITS-1:0] red_low;

  logic [app_pkg::COLOR_BITS-1:0] red;
  logic [app_pkg::COLOR_BITS-1:0] green;
  logic [app_pkg::COLOR_BITS-1:0] blue;

  always_comb begin
    low_mask = (
        SY[PATTERN_BITS-4:PATTERN_BITS-5] ==
        ~SX[PATTERN_BITS-4:PATTERN_BITS-5]
      ) ? CHANNEL_MAX[PATTERN_BITS-3:0]
        : CHANNEL_ZERO[PATTERN_BITS-3:0];

    red_low = {{PAD_BITS{1'b0}}, SX[PATTERN_BITS-3:0] & low_mask, 2'b0};
    red = (red_low | W) & ~A;
    green = (SX & (SY[PATTERN_BITS-2] ? CHANNEL_MAX : CHANNEL_ZERO) | W) & ~A;
    blue = SY | W | A;
  end

  // NOTE: each stage of sequential logic requires +1 compensation
  always_ff @(posedge pixel_clk) begin
    rgb_data <= {red, green, blue};
  end

endmodule
