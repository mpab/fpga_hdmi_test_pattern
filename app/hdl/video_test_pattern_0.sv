`timescale 1ns / 1ps
// ============================================================================
// File: video_test_pattern_0.sv
// Description: Video test pattern (horizontal colored bars)
// ============================================================================
module video_test_pattern_0 (
    input  logic                                    pixel_clk,
    input  logic                                    pixel_rst_n,  // synchronized to pixel_clk
    input  logic [                             1:0] res_sel,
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

  video_timing_pkg::video_timing_t cfg;
  assign cfg = get_video_timing(res_sel);

  logic [video_timing_pkg::COORD_BITS-1:0] bar_width;
  logic [2:0] bar_idx;
  logic [app_pkg::RGB_BITS-1:0] bar_rgb;

  assign bar_width = cfg.h_res >> 3;  // Divide active width by 8
  always_comb begin
    if (beam_x < bar_width * 1) bar_idx = 3'd0;  // White
    else if (beam_x < bar_width * 2) bar_idx = 3'd1;  // Yellow
    else if (beam_x < bar_width * 3) bar_idx = 3'd2;  // Cyan
    else if (beam_x < bar_width * 4) bar_idx = 3'd3;  // Green
    else if (beam_x < bar_width * 5) bar_idx = 3'd4;  // Magenta
    else if (beam_x < bar_width * 6) bar_idx = 3'd5;  // Red
    else if (beam_x < bar_width * 7) bar_idx = 3'd6;  // Blue
    else bar_idx = 3'd7;  // Black

    unique case (bar_idx)
      3'd0: bar_rgb = RGB_WHITE;
      3'd1: bar_rgb = RGB_YELLOW;
      3'd2: bar_rgb = RGB_CYAN;
      3'd3: bar_rgb = RGB_GREEN;
      3'd4: bar_rgb = RGB_MAGENTA;
      3'd5: bar_rgb = RGB_RED;
      3'd6: bar_rgb = RGB_BLUE;
      3'd7: bar_rgb = RGB_BLACK;
    endcase
  end

  // NOTE: each stage of sequential logic requires +1 compensation
  always_ff @(posedge pixel_clk) begin
    rgb_data <= bar_rgb;
  end

endmodule
