`timescale 1ns / 1ps
// ============================================================================
// File: app_pkg.sv
// Description: all module-level shared definitions and functions
// ============================================================================

import video_timing_pkg::*;

package app_pkg;
  localparam int COLOR_BITS = 10;
  localparam int RGB_BITS = 3 * COLOR_BITS;

  localparam logic [COLOR_BITS-1:0] CHANNEL_MAX = {COLOR_BITS{1'b1}};
  localparam logic [COLOR_BITS-1:0] CHANNEL_ZERO = {COLOR_BITS{1'b0}};
  localparam logic [RGB_BITS-1:0] RGB_WHITE = {CHANNEL_MAX, CHANNEL_MAX, CHANNEL_MAX};
  localparam logic [RGB_BITS-1:0] RGB_YELLOW = {CHANNEL_MAX, CHANNEL_MAX, CHANNEL_ZERO};
  localparam logic [RGB_BITS-1:0] RGB_CYAN = {CHANNEL_ZERO, CHANNEL_MAX, CHANNEL_MAX};
  localparam logic [RGB_BITS-1:0] RGB_GREEN = {CHANNEL_ZERO, CHANNEL_MAX, CHANNEL_ZERO};
  localparam logic [RGB_BITS-1:0] RGB_MAGENTA = {CHANNEL_MAX, CHANNEL_ZERO, CHANNEL_MAX};
  localparam logic [RGB_BITS-1:0] RGB_RED = {CHANNEL_MAX, CHANNEL_ZERO, CHANNEL_ZERO};
  localparam logic [RGB_BITS-1:0] RGB_BLUE = {CHANNEL_ZERO, CHANNEL_ZERO, CHANNEL_MAX};
  localparam logic [RGB_BITS-1:0] RGB_BLACK = {CHANNEL_ZERO, CHANNEL_ZERO, CHANNEL_ZERO};
endpackage
