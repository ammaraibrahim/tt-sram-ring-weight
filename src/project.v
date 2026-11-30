/*
 * SPDX-License-Identifier: Apache-2.0
 *
 * Port list of the analog layout in gds/tt_um_ammaraibrahim_sram_ring_weight.gds.
 * The circuit is only in the GDS, so the module body is empty. The ports are
 * Tiny Tapeout's analog template with the module renamed.
 */

`default_nettype none

module tt_um_ammaraibrahim_sram_ring_weight (
    input  wire       VGND,
    input  wire       VDPWR,    // 1.8v power supply
//    input  wire       VAPWR,    // 3.3v power supply
    input  wire [7:0] ui_in,    // Dedicated inputs
    output wire [7:0] uo_out,   // Dedicated outputs
    input  wire [7:0] uio_in,   // IOs: Input path
    output wire [7:0] uio_out,  // IOs: Output path
    output wire [7:0] uio_oe,   // IOs: Enable path (active high: 0=input, 1=output)
    inout  wire [7:0] ua,       // Analog pins, only ua[5:0] can be used
    input  wire       ena,      // always 1 when the design is powered, so you can ignore it
    input  wire       clk,      // clock
    input  wire       rst_n     // reset_n - low to reset
);

endmodule
