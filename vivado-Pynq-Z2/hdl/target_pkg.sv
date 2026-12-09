`timescale 1ns / 1ps
// ============================================================================
// File: target_pkg.sv
// Description: vivado Pynq-Z2 target global types, constants, etc.
// ============================================================================

import app_pkg::*;
import hdmi_clk_gen_pkg::*;

package target_pkg;

  localparam int COLOR_BITS = 8;
  localparam int RGB_BITS   = 3 * COLOR_BITS;

  function automatic logic [target_pkg::RGB_BITS-1:0] convert_rgb_app_to_target(
      input logic [app_pkg::RGB_BITS-1:0] rgb);
    convert_rgb_app_to_target = {
      rgb[2*app_pkg::COLOR_BITS+target_pkg::COLOR_BITS-1 : 2*app_pkg::COLOR_BITS],
      rgb[app_pkg::COLOR_BITS+target_pkg::COLOR_BITS-1 : app_pkg::COLOR_BITS],
      rgb[target_pkg::COLOR_BITS-1:0]
    };
  endfunction

endpackage
