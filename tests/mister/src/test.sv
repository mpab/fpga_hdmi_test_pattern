`timescale 1ns / 1ps

module test (
    input clk,
    input reset,

    input pal,
    input scandouble,
    input [1:0] buttons,

    output reg ce_pix,
    output     hvcnt_atzero,

    output reg HBlank,
    output reg HSync,
    output reg VBlank,
    output reg VSync,

    output reg [target_pkg::RGB_BITS-1:0] target_r8g8b8  // RGB_BITS = 3 * COLOR_BITS
);
  import target_pkg::*;
  mycore u_mycore (.*);

endmodule
