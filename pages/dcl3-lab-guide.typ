#import "/.inkycap/notebox.typ": *
#import "../lib/wiki.typ": *

#show: wiki-page.with(
  title: "DCL-3 Lab Guide",
  categories: ("Lab notes",),
  created: "2026-12-01",
)

What to connect, set and measure in the HAW lab *DCL-3*, part by part. The theory behind it is in #wlink("dcl3-visual-notes")[DCL-3 Visual Notes].

#toc()

= Prep tasks
Do these at home before the lab. The answers and pictures are in #wlink("dcl3-visual-notes")[DCL-3 Visual Notes].

- *0.1* Prep task 1: sketch the signals in time
- *0.2* Prep task 2: sketch the spectra
- *0.3* Prep task 3: choose the decision threshold
- *0.4* Get the Matlab script ready (appendix B)

= Setup
This is the bench and what to set on it. Red numbers = you set or turn this. Gray numbers = only where it is.

== The bench
All instruments on the table, so you know where to find each one.

#interactive("interactive/dcl3-lab-guide.html?part=photo-bench", title: "The bench")

== PNG
The PNG makes the random bits. Set it before every part.

#interactive("interactive/dcl3-lab-guide.html?part=photo-png", title: "PNG")

== Function generator
It makes the 20 kHz carrier for both mixers.

#interactive("interactive/dcl3-lab-guide.html?part=photo-scopegen", title: "Function generator")

== Lab board
You don't use every jack at once. The wiring grows part by part, and once a cable is in, it stays.

#interactive("interactive/dcl3-lab-guide.html?part=photo-board", title: "Lab board")

== Other settings
The rest of the bench settings in one place.

#table(
  columns: 2,
  [Setting], [Value],
  [Scope trigger], [Ext. trigger (back) ← PNG Sync],
  [Extra scope inputs], [D0 Clock · D1 `Mod_In` · D2 Discharge · D3 `Det_Out`],
  [Spectrum analyzer range], [0–20 · 0–40 · 0–80 kHz: set the stop frequency per task],
  [Analyzer setup file], [`D:\UPV\DC-Lab\Spek20k.set`],
  [Board supply], [±15 V and GND],
)

#warning(title: "Careful")[Connectors sit on the bare board, so plug gently. Don't touch anything under the plexiglass: the heat sinks are hot.]

= Lab steps
Do the parts in this order. Each part keeps the cables from the part before and adds new ones.

== Part 1: PNG
Look at the random bits from the PNG in time and in frequency.

#interactive("interactive/dcl3-lab-guide.html?part=wire-p1", title: "Part 1 wiring")

*Time*
- *1.1* Show the PNG signal on the scope

*Spectrum*
- *1.2* Spectrum 0–20 kHz, no averaging
- *1.3* Spectrum 0–20 kHz, with averaging

*DC part*
- *1.4* DC component: check that the scope (Measure → Mean) and the analyzer (line at 0 Hz) give the same value

== Part 2: Modulator
Multiply the bits with the carrier and look at the result.

#interactive("interactive/dcl3-lab-guide.html?part=wire-p2", title: "Part 2 wiring")

*Connect*
- *2.1* Connect PNG TTL out → `Mod_IN`
- *2.2* Connect function generator → `Carrier-Mod_IN`

*Set*
- *2.3* Turn `Mod_In_Offset` (the adder on the board) for OOK or BPSK

*Measure*
- *2.4* Scope: `Mod_In` + `RF_Out`, about 2 and 20 symbols
- *2.5* Spectrum of `RF_Out`, 0–40 kHz

== Part 3: Demodulator
Multiply the received signal with the carrier again to get the bits back. `RF_OUT` goes through the channel unit Σ into `Aux`: Σ does nothing yet, but then you don't need to rewire for the noise in Part 5.

#interactive("interactive/dcl3-lab-guide.html?part=wire-p3", title: "Part 3 wiring")

*OOK*
- *3.1* Set OOK with `Mod_In_Offset`
- *3.2* Spectrum of `Demod_Out`, 0–80 kHz
- *3.3* Scope: `Mod_In`, `RF_Out`, `Demod_Out`, about 2 and 20 symbols

*BPSK*
- *3.4* Repeat 3.2 and 3.3 with BPSK

*Decide*
- *3.5* Choose ASK (OOK) or BPSK for the rest, not both (ask the staff)

*Extra*
- *3.6* `Demod_OUT` → low-pass filter → scope

== Part 4: Matched filter and threshold
Set the sampling point and the threshold so the receiver decides each bit right.

#interactive("interactive/dcl3-lab-guide.html?part=wire-p4", title: "Part 4 knobs and probes")

*Think*
- *4.1* Where is the best threshold? (answer in the report)

*Set*
- *4.2* Sampling-Point: start fully left, turn until the S&H reads the top
- *4.3* Carrier amplitude: levels 0 / 1 V (OOK) or ±0.5 V (BPSK)
- *4.4* Decision-Level: 0.5 V (OOK) or 0 V (BPSK)

*Measure*
- *4.5* Scope: `Int_S&H_Out` + `Dec_Level`
- *4.6* Scope: `Int_Out`, `Int_S&H_Out`, `Mod_In`, `Det_Out`

== Part 5: BER
Add noise on purpose and count the wrong bits, to get the points of the BER curve. Set the PNG period to 2¹⁶−1. The noise goes in through the channel unit Σ.

#interactive("interactive/dcl3-lab-guide.html?part=wire-p5", title: "Part 5 wiring")

Once, before the sweep: *`U_ES`* = the RMS voltmeter reading at `Int-S&H_OUT` with the noise unplugged (5.5).

Then for every noise level, write 3 numbers:
+ *`U_E`*: the RMS voltmeter reading at `Int-S&H_OUT`, the signal with noise.
+ *`U_NG`* (noise): the setting on the noise generator, in `V_RMS` or dB, whichever unit you chose in 5.3.
+ *BER*: the number on the BER meter.

*A. Look: two example noise levels*
- *5.1* Scope with noise: a) −40 dB, b) −30 dB
- *5.1b* Extra: eye diagram on `Int_OUT` (trigger on the clock, persistence on), −40 dB vs −30 dB

*B. Reference: no noise*
- *5.2* RMS voltmeter on `Int_S&H_Out`
- *5.3* Choose the noise unit: `V_RMS` or dBr (keep it)
- *5.4* Unplug the noise, then set Datenverschiebung on the BER meter until BER = 0
- *5.5* No noise: measure `U_ES`

*C. Sweep: the BER curve points*
#info(title: "Reading the BER meter")[BER = display ÷ bits checked. The *Fehlerrate* switch sets the bits checked: 10⁻⁴ → 10,000 bits (display 2500 → BER 0.25), 10⁻⁵ → 100,000 bits. Fewer than 20 errors on the display → turn to a smaller setting.]

- *5.6* Reconnect the noise generator
- *5.7* Rule from here on: write 3 numbers per noise level
- *5.8* Turn the noise generator up (dB closer to 0) until BER ≈ 0.25
- *5.9* Now turn the noise generator down, −1 dB per step, one row each
- *5.10* Stop when wrong bits are very rare (BER 10⁻⁴ … 10⁻⁵)

= BER data sheet
Type in your numbers from Part 5. The SNR, the curve and the Matlab arrays appear by themselves.

- *`U_ES`*: RMS voltmeter at `Int-S&H_OUT`, noise unplugged. Measure once (5.5).
- *`U_E`*: RMS voltmeter at `Int-S&H_OUT`, with noise. Measure in every row.
- *`U_NG`*: the level you set on the noise generator (`V_RMS`, or dBr). Read it off the generator in every row.
- *`U_E` and `U_NG` at BER ≈ 0.25*: not new, just the values from your first row (5.8).

#interactive("interactive/dcl3-lab-guide.html?part=sheet", title: "BER data sheet")

= Evaluation
What goes into the lab report.

- *6.1* Notes during the lab: a few sentences per task
- *6.2* Compare measurements with your preparation
- *6.3* Plot BER against SNR (log scale)
- *6.4* Influence of the threshold on the BER curve
- *6.5* Hand in before the next lab
