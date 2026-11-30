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

== Threshold and BER
With noise, the value at `Int_S&H_Out` is never exactly 0 V or 1 V. The threshold (`Dec_Level`) decides: above = 1, below = 0. Red dots are bit errors.

#interactive("interactive/dcl3-visual-notes.html?part=ber", title: "Threshold and BER")

#important[Best threshold = exactly in the middle: 0.5 V for OOK, 0 V for BPSK. BER = wrong bits ÷ all bits (no unit).]

The lab measures one curve: BER against SNR. More SNR = fewer errors.

#interactive("interactive/dcl3-visual-notes.html?part=bercurve", title: "BER curve")

+ No noise: measure `U_ES` (RMS at `Int_S&H_Out`). BER = 0.
+ Turn the noise up until BER ≈ 0.25. Write down `U_E`, the noise setting and the BER.
+ Turn the noise down 1 dB at a time and write them down again.
+ Stop at BER ≈ 10⁻⁴ to 10⁻⁵. Plot BER against SNR in Matlab.

#tip[You need at least 20 errors for a reliable BER, so small BERs take longer (10⁻⁵ ≈ 12.5 s).]

= Prep tasks

== Task 1–2: Time and frequency
Task 1 = oscilloscope (time). Task 2 = spectrum analyzer (frequency). Click a pin or a signal name to see what it is.

#interactive("interactive/dcl3-visual-notes.html?part=lab", title: "Task 1–2: Time and frequency")

== Task 3: Threshold
Noise spreads each level into a bell curve. The shaded tails on the wrong side of the threshold are bit errors.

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
