## How it works

This block stores eight 8-bit weights for a silicon microring and puts the selected one on the ring as a voltage, through analog pin ua[0]. In a photonic neural network the ring lets part of the light through, and the reverse bias on its PN junction sets how much.

![Layout of the two tiles, 161 x 225.76 um](layout.png)

The weights sit in an 8 x 8 array of six-transistor SRAM cells, one weight per row. Each column of cells shares two wires called bitlines. While the precharge input PCB is low, all of them are pulled up to the 1.8 V supply (VDPWR). When PCB goes high, the row chosen by RA[2:0] puts all eight of its bits on the bitlines at once, and eight latches catch them. The latches keep their bits while the bitlines are precharged.

The latched bits drive an 8-bit R-2R ladder. Its output on ua[0] is VMRR = VDPWR x code / 256, where code is the stored weight (0 to 255). That covers 0 V to one step below VDPWR in steps of about 7 mV. The ladder uses 25 bars of high-resistance poly, each 1.41 x 63 um and about 90 kOhm. A dummy bar tied to ground sits at each end of the row.

Writing goes one bit at a time. CA[2:0] picks the column through a column decoder and a column switch, and a write driver writes DIN into the selected cell while WE is high. A latch-type sense amplifier can read one bit back on RD and RDB while SAE is high, so the memory can be tested without the analog output.

The block has 656 transistors and 27 resistors in 84 x 143 um, all standard 1.8 V sky130 devices. Python scripts drew the layout. It was checked with Magic and netgen, and the circuit read back out of the layout was simulated in ngspice. Nothing has been measured on silicon yet. There is no clock, and clk, ena and rst_n are not connected.

## How to test

The block has no clock. Each input is a 1.8 V logic level that stays put until the next step, and the steps can be as slow as needed. RA and CA may change only while PCB is low. A selected row holds one bitline of each column low, and a low bitline is how a cell is written, so an address that moves while PCB is high can write the old row's bits into the new row. Every operation therefore starts by taking PCB low:

```
write one bit     PCB low | set RA, CA, DIN | PCB high | WE high | WE low
select a weight   PCB low | set RA | PCB high
read one bit      PCB low | set RA, CA | PCB high | SAE high, read RD | SAE low
```

Start with PCB high and WE and SAE low. The chip only reads its uio pins (every uio output enable is tied to ground), so drive uio[0] (PCB) and uio[1] (SAE) from the board along with ui[0] to ui[7], and read RD and RDB on uo[0] and uo[1]. Each step changes pins in only one of the two groups, ui or uio, so a microcontroller that writes one 8-pin group at a time keeps the order.

CA is the bit number and DIN the bit's value, with CA = 0 the least significant bit and CA = 7 the most significant. For example, 36 is 00100100 in binary, so storing it in row 1 takes eight writes with RA = 1: DIN = 1 at CA = 2 and CA = 5, and DIN = 0 at the other six. The shortest WE pulse simulated is 7 ns.

The latches take a new bit whenever a bitline is pulled low. A write and a read-back both pull bitlines low, so either one can change ua[0] while it happens. Select the wanted row again afterwards.

Read RD and RDB only while SAE is high. With SAE low either output can sit between the rails for microseconds.

At power-up the cells and the latches hold arbitrary values. ua[0] sits at an unknown code until the weights are written and a row is selected.

PCB may stay low between steps, and ua[0] keeps its value while it does, but take PCB high again once the address is set. With PCB low the selected row draws a static current, about 1.5 mA from VDPWR at 1.8 V in simulation (0.7 to 2.4 mA over corners), against about 17 uA with PCB high. That current reaches the row through a single via, at 5 to 8 times the PDK's lifetime guideline for one via, so keep PCB low only around an address change.

This order was simulated on the circuit read back out of the layout, wiring capacitance included, with 1 microsecond between steps. Four of the selections were repeated with PCB held low for 50 microseconds. It ran at 7 corners of transistor speed, temperature and supply for the block on its own, and at 3 for the block wired into the tiles. All 64 bits read back, and once ua[0] had settled every weight was within 0.65 LSB, with a model of the ring and its 40 MOhm of leakage on ua[0]. The memory itself settles within a nanosecond or two of each step, so slower steps behave the same.

For a first test, write 0, 36, 73, 109, 146, 182, 219 and 255 into rows 0 to 7 and read all 64 bits back. Then select each row in turn and measure ua[0]. Each reading should be VDPWR x code / 256. At VDPWR = 1.8 V that is 0, 0.253, 0.513, 0.766, 1.027, 1.280, 1.540 and 1.793 V for rows 0 to 7. To turn a reading back into a weight, take 256 x ua[0] / VDPWR. Measure the supply too, because the full scale is VDPWR: a 1 % change in supply moves the top code by 2.5 LSB.

The DAC's output resistance is about 90 kOhm (80 to 101 kOhm over temperature in simulation), so whatever is connected to ua[0] loads it. In simulation a load below about 27 MOhm puts the top codes more than 1 LSB low. A 10 MOhm handheld meter or a 1 MOhm scope input is too low for 1 LSB readings: use an op-amp follower between ua[0] and the instrument. In simulation, with Tiny Tapeout's analog pin modelled as 500 ohm in series and 5 pF (the worst case they give for it), the output settles in about 3 microseconds. A board and a probe add to that, so allow tens of microseconds after a selection.

## External hardware

An op-amp follower on ua[0], then a voltmeter or an oscilloscope. Without the follower, the instrument's input resistance needs to be well above 27 MOhm. To drive a ring, connect the cathode of its PN junction to ua[0] and the anode to ground, through a follower if the wiring is long. The junction's leakage loads the output too: in simulation, a leakage resistance below about 27 MOhm puts the error at full scale over 1 LSB. Tiny Tapeout's analog specs page, https://tinytapeout.com/specs/analog/, describes their analog pins.
