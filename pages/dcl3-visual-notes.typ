#import "/.inkycap/notebox.typ": *
#import "../lib/wiki.typ": *

#show: wiki-page.with(
  title: "DCL-3 Visual Notes",
  categories: ("Lab notes",),
  created: "2026-11-29",
)

Interactive notes for the HAW lab *DCL-3* "Impulse transmission, sync, matched filter, bit errors".

#toc()

= Background theory

== Carrier and keying
The carrier is a 20 kHz sine wave that carries the bits. The modulator multiplies the bits with the carrier.

#interactive("interactive/dcl3-visual-notes.html?part=keying", title: "Carrier and keying")

#important[What you multiply the carrier with decides the method: 0/1 gives OOK, −1/+1 gives BPSK.]

== Spectrum
Every signal is a sum of sine waves. The spectrum shows which frequencies are inside and how strong they are.

#interactive("interactive/dcl3-visual-notes.html?part=spectrum", title: "Spectrum")

#important[Sine = one line. DC = a line at 0 Hz. Rectangle bits = a hill (sinc²) with zeros at 1/T, 2/T, … Bit time T = 1 / bit rate.]

== Multiplying two waves
A mixer multiplies two waves. The result is two new waves: the difference and the sum of the frequencies.

#interactive("interactive/dcl3-visual-notes.html?part=mixing", title: "Multiplying two waves")

#important[4 kHz × 20 kHz = 16 kHz + 24 kHz, each half as big.]

== Modulate and demodulate
The whole trip of the bits in six steps. Click a step. Under each step is the lab connector where you measure it.

#interactive("interactive/dcl3-visual-notes.html?part=modem", title: "Modulate and demodulate")

#important[Modulator = steps 1–2 (one mixer). Demodulator = steps 3–6: the mixer is only its first block.]

== Matched filter
`Demod_Out` is messy: noise and a 40 kHz wiggle. If the receiver looked at only one instant, a noise spike could fool it.

So the integrator (OP2 + C) adds up the whole bit. The signal builds up, the noise and the wiggle cancel out. Move "Look at" to find an instant where one point gives the wrong answer.

#interactive("interactive/dcl3-visual-notes.html?part=matched", title: "Matched filter")

- *Discharge* empties the integrator after each bit, so every bit starts from 0.
- For rectangle bits, adding up exactly one bit is the best way to fight noise. That is why the script calls it the "exact matched filter".

#important[Matched filter = integrator (OP2 + C) + Discharge. There is no extra filter box.]

*In the lab:*
- `Int_Out` shows one ramp per bit (step 4 above).
- Turn the Sampling-Point knob so the S&H reads at the top of the ramp, at the end of the bit.

== Threshold and BER
With noise, the value at `Int_S&H_Out` is never exactly 0 V or 1 V. The threshold (`Dec_Level`) decides: above = 1, below = 0. Red dots are bit errors.

#interactive("interactive/dcl3-visual-notes.html?part=ber", title: "Threshold and BER")

#important[Best threshold = exactly in the middle: 0.5 V for OOK, 0 V for BPSK.]

== BER and SNR
*BER (bit error ratio):* how many bits arrive wrong.\
BER = wrong bits ÷ all bits. Example: 10 wrong out of 1,000,000 → BER = 10⁻⁵. Small is good.

*SNR (signal-to-noise ratio):* how strong the signal is compared with the noise.\
SNR = signal power ÷ noise power, usually in dB. Large is good.

*How they connect:* the signal is the distance between the two hills, the noise is how wide they are.

#interactive("interactive/dcl3-visual-notes.html?part=snr", title: "BER and SNR")

- High SNR: narrow hills, almost no bit crosses the threshold. BER is tiny.
- Low SNR: wide hills overlap, many bits cross. BER is large.

#important[SNR is the cause, BER is the result. More SNR = fewer errors.]

*In the lab (task 5):*
+ Change the noise. This changes the SNR.
+ For each noise level, calculate the SNR (Appendix A) and read the BER from the BER meter.
+ Plot BER (log scale) against SNR in dB. The curve goes down to the right.

#interactive("interactive/dcl3-visual-notes.html?part=bercurve", title: "BER curve")

== Eye diagram
An eye diagram draws every bit on top of the others: the scope is triggered on the bit clock, so each new bit starts at the same place on the screen.

Here it shows `Int_Out`: the ramps that go up are 1s, the flat ones are 0s. At the sampling point the S&H reads them. Move the noise and watch the gap between them.

#interactive("interactive/dcl3-visual-notes.html?part=eye", title: "Eye diagram")

#important[Open eye at the sampling point = 1s and 0s are clearly apart = few errors. More noise closes the eye = more bit errors.]

= Prep tasks

== Task 1–2: Time and frequency
Task 1 = oscilloscope (time). Task 2 = spectrum analyzer (frequency). Click a pin or a signal name to see what it is.

#interactive("interactive/dcl3-visual-notes.html?part=lab", title: "Task 1–2: Time and frequency")

== Task 3: Threshold
Noise spreads each level into a bell curve. The y-axis shows how often each voltage appears. The shaded tails on the wrong side of the threshold are bit errors.

#interactive("interactive/dcl3-visual-notes.html?part=noise", title: "Task 3: Threshold")

#important[Threshold away from the middle → the BER curve moves right: you need more SNR for the same BER.]

= Quick reference

#table(
  columns: 2,
  [Idea], [Formula or rule],
  [Period and bit time], [`T = 1 / f` (1/kHz = ms)],
  [Multiplying waves], [`cos a · cos b = ½cos(a−b) + ½cos(a+b)`],
  [Demodulation], [`cos² = ½ + ½cos(2ωt)` → bits + 40 kHz part],
  [Best threshold], [Exactly in the middle: 0.5 V for OOK, 0 V for BPSK],
  [Powers add], [`U_E² = U_ES² + U_EN²`],
  [Constant c (once, at BER ≈ 0.25)], [`c = (U_E² − U_ES²) / U_NG²`],
  [SNR], [`SNR = U_ES² / (c · U_NG²)`, `SNR_dB = 10·log10(SNR)`],
  [Ideal BPSK], [`BER = Q(√SNR)`],
)

#table(
  columns: 2,
  [Connector], [What it is],
  [`Mod_In`], [Bits from the PNG (after `Mod_In_Offset`)],
  [`Carrier_In`], [20 kHz sine, 0.3 Vpp],
  [`RF_Out` / `RF_In`], [Modulated signal (pass-band)],
  [`Demod_Out`], [After the second mixer: bits + 40 kHz part],
  [`Int_Out`], [Integrator = matched filter output],
  [`Discharge`], [Reset pulse for the integrator at each new bit],
  [`Int_S&H_Out`], [Sampled and held value at the end of each bit],
  [`Dec_Level`], [Decision threshold],
  [`Det_Out`], [Received bits (0 or 1)],
  [`Noise_In`], [Noise input (low-pass filtered, 8 kHz)],
)
