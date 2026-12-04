# DE10 Nano/MiSTer Notes

Steps

- clone template project from <https://github.com/MiSTer-devel/> -> ./out
- copy ./out/template -> ./out/mister
- patch files in ./out/mister

Patch overview

```text
./out/Template_MiSTer/Template.sv copied to ./out/mister/mister.sv and patched
./out/mister/rtl/mycore.v replaced by rtl application wrapper
./out/mister/files.qip updated with new HDL assets
```

## Mister pixel-clock / CE_PIXEL notes

### Signal roles

| Signal | Meaning | Correct use |
|---|---|---|
| `clk` / `clk_sys` | Mister framework video clock | Connect to the core's `clk`; `CLK_VIDEO = clk_sys`. Use it as `pixel_clk` only when every video-clock tick is a pixel. |
| `ce_pix` / `CE_PIXEL` | Pixel-clock enable proportional to the pixel clock, not a drawing-valid signal | `ce_pix` is the input clock-enable used by `video_mixer` / `arcade_video`; `CE_PIXEL` is the output clock-enable exported to the framework. `CE_PIXEL = 1` means `ce_pix == pixel clock`: one pixel per video-clock tick. A lower duty cycle generated with a divider or `CEGen` reduces the pixel rate and slows the demo. |
| `beam_active` | Beam is inside the active drawing area | Connect to `video_source.beam_active`; `video_timing_signals` exports it as `VGA_DE = ~(HBlank | VBlank)`. It is not `CE_PIXEL`. |
| `scandouble` | Display-mode flag | Connect to a scandoubler/mixer layer. It is not a substitute for `ce_pix`; any rate change made for scanline doubling must be an explicit resolution/rate decision. |

Do not wire `CE_PIXEL` from `VGA_DE` or `beam_active`.

### Pixel rate and divider logic

`ce_pix` is a duty-cycle signal, not the drawing-valid signal. To select the pixel rate:

- Full rate: set `ce_pix = 1` and use the framework clock as `pixel_clk`.
- Reduced rate: generate `ce_pix` with a clock divider, e.g. `ce_pix <= !div`, or use `CEGen` for fractional division. Use the resulting pixel-rate clock for both `video_timing_signals` and `video_source`; otherwise counters and source advance out of phase.
- Frame rate is `pixel_rate / (H_total * V_total)`. For an 800 x 525 timing configuration, one frame is 420,000 pixel-clock ticks.
- A lower `ce_pix` duty cycle reduces output pixels per video-clock tick; it does not make the signal `VGA_DE`.

### Example wiring pattern

At the framework level:

```verilog
assign CLK_VIDEO = clk_sys;
assign CE_PIXEL = ce_pix;
assign VGA_DE = ~(HBlank | VBlank);
assign VGA_HS = HSync;
assign VGA_VS = VSync;
```

In the core adapter:

```verilog
logic pixel_clk;

// Full-rate application: every video-clock tick is a pixel.
assign pixel_clk = clk;
assign ce_pix = 1;

video_timing_signals vts (
    .pixel_clk(pixel_clk),
    .pixel_rst_n(~reset),
    .res_sel(res_sel),
    .beam_active(beam_active),
    .beam_x(beam_x),
    .beam_y(beam_y),
    .beam_at_zero(hvcnt_atzero),
    .frame_start(frame_start),
    .line_start(line_start)
);

video_source vs (
    .pixel_clk(pixel_clk),
    .pixel_rst_n(~reset),
    .res_sel(res_sel),
    .beam_active(beam_active),
    .beam_x(beam_x),
    .beam_y(beam_y),
    .frame_start(frame_start),
    .line_start(line_start),
    .red(red),
    .green(green),
    .blue(blue)
);
```
