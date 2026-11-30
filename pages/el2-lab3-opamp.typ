#import "/.inkycap/notebox.typ": *
#import "../lib/wiki.typ": *
#import "@preview/cetz:0.3.4"

// block and arrow helpers for cetz diagrams
#let blk(pos, name, body, w: 3, h: 1.3, fill: none, stroke: black) = {
  let (x, y) = pos
  cetz.draw.rect((x - w / 2, y - h / 2), (x + w / 2, y + h / 2), name: name, fill: fill, stroke: 0.6pt + stroke)
  cetz.draw.content(name, body)
}
#let pick-color = rgb("#0645ad")
#let calc-color = rgb("#c05a00")
#let pk(x) = text(fill: pick-color, weight: "bold", x)
#let cl(x) = text(fill: calc-color, weight: "bold", x)
#let arr(a, b) = cetz.draw.line(a, b, mark: (end: ">", fill: black), stroke: 0.6pt)

#show: wiki-page.with(
  title: "EL2 Lab 3: Op-amp for CB radio",
  categories: ("Lab notes",),
  created: "2026-11-29",
)

Interactive notes for the HAW lab *Electronics 2, Task 3* "Operational amplifier": make a CB radio signal fit an ADC with a 741, and find where the 741 stops working.

#toc()

= The big picture
The op-amp is a bridge: it takes the small radio signal and makes it fit the ADC. Each unit below answers one question about this bridge.

#draw(width: 15cm, text(9pt, cetz.canvas(length: 0.9cm, {
  import cetz.draw: *
  content((0, 1.5), [*Spectrum* \ What comes in?])
  content((4.5, 1.5), [*Summing amplifier* \ How do I change it?])
  content((9, 1.5), [*ADC range* \ What must come out?])
  blk((0, 0), "in", [*Radio signal* \ 40 sines, ±50 mV], w: 3.2)
  blk((4.5, 0), "amp", [*Op-amp (summing)* \ ×10 and +0.5 V], w: 4)
  blk((9, 0), "adc", [*ADC* \ reads only 0 … 1 V], w: 3.2)
  blk((4.5, -2.2), "lim", [*GBW + slew rate* \ Fast enough?], w: 3.4)
  blk((9, -2.2), "fft", [*FFT* \ Check the result], w: 3.2)
  arr("in.east", "amp.west")
  arr("amp.east", "adc.west")
  arr("lim.north", "amp.south")
  arr("fft.north", "adc.south")
})))

#important[Spectrum = the input. ADC range = the goal. Summing amplifier = how. GBW and slew rate = does it really work. FFT = the proof.]

= Signal and ADC
You need this for Part 1: to describe the CB radio signal that comes in.

== Spectrum
The lab sheet writes the signal as a sum of 40 sine waves (equation 1):

#draw(width: 12cm, $ v_"LF" (t) = sum_(c=0)^(39) alpha dot sin(2 pi t dot (f_1 + c dot f_c)) $)

- `α = 50 mV`: the amplitude of every channel
- `f1 = 1 kHz`: the frequency of the first channel
- `fc = 10 kHz`: the distance between two channels
- `c = 0 … 39`: a counter, so channel number n = c + 1

So each channel is one plain sine wave:

#draw(width: 12cm, $ v_n (t) = 50 "mV" dot sin(2 pi f_n t) quad "with" quad f_n = 1 "kHz" + (n - 1) dot 10 "kHz" $)

A spectrum shows which frequencies are inside a signal and how big they are. One sine has exactly one frequency, so it shows up as one line: at `fn`, with height 50 mV.

#interactive("interactive/el2-lab3-opamp.html?part=spectrum", title: "Spectrum")

#important[One sine = one line at its frequency. The 40 channels = 40 lines, from 1 kHz (channel 1, c = 0) to 391 kHz (channel 40, c = 39).]

= Amplifier design
You need this for Part 1 and 2: from the ADC range to the resistor values, in four steps.

== Step 1: Gain and offset
An ADC (analog-to-digital converter) turns a voltage into a number. It can only read voltages inside its input range. The lab sheet gives this range: 0 to 1 V. It is a fixed property of the ADC, so we cannot choose it: the amplifier has to adapt the signal to it. Our signal swings between −50 mV and +50 mV: too small, and half of it is negative.

An amplifier with gain G and offset `U_off` changes the signal like this:

#draw(width: 12cm, $ u_"out" = G dot u_"in" + U_"off" $)

The gain G is how many times bigger the signal must get:

#draw(width: 12cm, $ G = "ADC range" / "input swing" = (1 "V" - 0 "V") / (50 "mV" - (-50 "mV")) = (1 "V") / (100 "mV") = 10 $)

The offset moves the middle of the signal (0 V) to the middle of the ADC range:

#draw(width: 12cm, $ U_"off" = "middle of the ADC range" = (1 "V" + 0 "V") / 2 = 0.5 "V" $)

Click through the steps, then try your own values in step 4.

#interactive("interactive/el2-lab3-opamp.html?part=design", title: "Gain and offset")

#important[Gain fixes the size, offset fixes the position. ±50 mV needs gain 10 (→ ±0.5 V) and an offset of +0.5 V (→ 0 … 1 V).]

== Step 2: Summing amplifier
A summing amplifier can do gain and offset in one circuit. It is an inverting amplifier with more than one input resistor: one input gets the signal, one input gets a constant voltage.

#draw(width: 13cm, text(9pt, cetz.canvas(length: 0.8cm, {
  import cetz.draw: *
  // op-amp
  line((4, 1.2), (4, -1.2), (6.2, 0), close: true, stroke: 0.6pt)
  content((4.35, 0.6), [$-$])
  content((4.35, -0.6), [$+$])
  // input U1 through R1
  content((-1.1, 1.8), [$U_1$ (signal)], anchor: "east")
  line((-1, 1.8), (0, 1.8), stroke: 0.6pt)
  rect((0, 1.62), (1.4, 1.98), stroke: 0.6pt)
  content((0.7, 2.35), [$R_1$])
  line((1.4, 1.8), (2.4, 1.8), (2.4, 0.6), stroke: 0.6pt)
  // input U2 through R2
  content((-1.1, 0.6), [$U_2$ (DC)], anchor: "east")
  line((-1, 0.6), (0, 0.6), stroke: 0.6pt)
  rect((0, 0.42), (1.4, 0.78), stroke: 0.6pt)
  content((0.7, 1.15), [$R_2$])
  line((1.4, 0.6), (4, 0.6), stroke: 0.6pt)
  // feedback R5
  line((3, 0.6), (3, 2.9), (4.4, 2.9), stroke: 0.6pt)
  rect((4.4, 2.72), (5.8, 3.08), stroke: 0.6pt)
  content((5.1, 3.45), [$R_5$])
  line((5.8, 2.9), (7, 2.9), (7, 0), stroke: 0.6pt)
  // output
  line((6.2, 0), (8, 0), stroke: 0.6pt)
  content((8.1, 0), [$u_A$ (to the ADC)], anchor: "west")
  // plus input to ground
  line((4, -0.6), (3.4, -0.6), (3.4, -1.4), stroke: 0.6pt)
  line((3.1, -1.4), (3.7, -1.4), stroke: 0.6pt)
  line((3.2, -1.55), (3.6, -1.55), stroke: 0.6pt)
  line((3.3, -1.7), (3.5, -1.7), stroke: 0.6pt)
  // junction dots
  circle((2.4, 0.6), radius: 0.06, fill: black, stroke: none)
  circle((3, 0.6), radius: 0.06, fill: black, stroke: none)
  circle((7, 0), radius: 0.06, fill: black, stroke: none)
})))

#draw(width: 12cm, $ u_A = -R_5 dot (U_1 / R_1 + U_2 / R_2 + dots) = -(R_5 / R_1) dot U_1 - (R_5 / R_2) dot U_2 - dots $)

Each input gets its own gain `−R5/R`. With the signal at U1 and a constant voltage at U2, the output has two parts:

#draw(width: 12cm, $ "signal part" = -(R_5 / R_1) dot U_1 $)

#draw(width: 12cm, $ "offset part" = -(R_5 / R_2) dot U_2 $)

The minus sign flips the sine upside down. For a sine that does not matter.

#important[The signal part makes the gain, the offset part makes the offset. Both come from one circuit.]

== Step 3: Choosing the values
The lab sheet only gives the goal from Step 1: gain −10 and offset +0.5 V. The resistors and U2 are our choice. Look at the circuit formula: each part of it has one job.

#draw(width: 14cm, $ u_A = underbrace(-cl(R_5) / pk(R_1) dot U_1, "gain part: must be " -10 dot U_1) quad underbrace(- cl(R_5) / cl(R_2) dot pk(U_2), "offset part: must be " +0.5 "V") $)

Colors: #pk[blue = we pick it], #cl[orange = we calculate it]. We pick two values freely, then calculate the other two, in this order:

*Step A: #pk[Pick R1].* Not too small (too much current), not too large (noise). Typical is 1 kΩ to 100 kΩ. We take R1 = 1 kΩ.

*Step B: #cl[Calculate R5] from the gain part.*

#draw(width: 12cm, $ -cl(R_5) / pk(R_1) = -10 quad => quad cl(R_5) = 10 dot pk(R_1) = 10 dot 1 "k"Omega = cl(10 "k"Omega) $)

*Step C: #pk[Pick U2].* U2 is a constant DC voltage. We take it from the op-amp supply (±15 V), so no extra device is needed. It must be negative: the offset part has a minus sign, and minus × minus = plus. So U2 = −15 V.

*Step D: #cl[Calculate R2] from the offset part.*

#draw(width: 12cm, $ -R_5 / cl(R_2) dot pk(U_2) = 0.5 "V" quad => quad cl(R_2) = -(R_5 dot pk(U_2)) / (0.5 "V") = -(10 "k"Omega dot (-15 "V")) / (0.5 "V") = cl(300 "k"Omega) $)

Move R2 and see how the offset (grey) changes. At 300 kΩ the output fits 0 … 1 V.

#interactive("interactive/el2-lab3-opamp.html?part=summing", title: "Choosing the values")

#tip[If you do not want to use the −15 V supply: a separate DC source works too. For example U2 = −1 V needs R2 = 20 kΩ. Ask in the lab which source to use.]

#important[Pick R1 and U2, calculate R5 and R2. Only the ratio R5/R1 sets the gain.]

== Step 4: Check
Put the chosen values into the circuit formula, then test the lowest and the highest input. Both must land on the ends of the ADC range:

#draw(width: 12cm, $ u_A = -10 dot U_1 + 0.5 "V" $)

#draw(width: 12cm, $ U_1 = +50 "mV": u_A = -0.5 "V" + 0.5 "V" = 0 "V" quad quad U_1 = -50 "mV": u_A = +0.5 "V" + 0.5 "V" = 1 "V" $)

The output is upside down (+50 mV gives 0 V), because the amplifier is inverting. Build the circuit in LTspice and check this before the lab.

#important[Both ends land on 0 V and 1 V: the design fits the ADC.]

= Limits of the 741
You need this for Part 3: to find the channel where the 741 cannot keep up any more.

== Gain-bandwidth
A real op-amp has less gain at high frequencies. The gain-bandwidth product (GBW, about 1 MHz for the 741) says: gain × bandwidth stays the same. For the bandwidth you must use the *noise gain*, which counts all input resistors together (in parallel):

#draw(width: 12cm, $ "NG" = 1 + R_5 / (R_1 parallel R_2) approx 1 + (10 "k"Omega) / (0.997 "k"Omega) approx 11 quad quad f_c = "GBW" / "NG" approx (1 "MHz") / 11 approx 91 "kHz" $)

Above `f_c` the gain falls like a first-order low-pass:

#draw(width: 12cm, $ |G(f)| = 10 / sqrt(1 + (f / f_c)^2) $)

At `f = f_c` the gain is 71 % (−3 dB). It is 50 % at `f = √3 · f_c ≈ 158 kHz`.

#interactive("interactive/el2-lab3-opamp.html?part=gbw", title: "Gain-bandwidth")

#important[Above about 91 kHz the gain falls. Higher channels come out smaller: the circuit acts like a low-pass filter.]

== Slew rate
The slew rate (SR) is the fastest the output voltage can change: 0.5 V/µs for the 741. A sine is steepest when it crosses its middle line:

#draw(width: 12cm, $ u(t) = hat(u) dot sin(2 pi f t) quad => quad lr(|(dif u) / (dif t)|)_max = 2 pi f dot hat(u) $)

The op-amp can only follow if this slope is not bigger than SR. With an output amplitude of 0.5 V:

#draw(width: 12cm, $ 2 pi f dot hat(u) <= "SR" quad => quad f_max = "SR" / (2 pi hat(u)) = (0.5 "V/µs") / (2 pi dot 0.5 "V") approx 159 "kHz" $)

#interactive("interactive/el2-lab3-opamp.html?part=slew", title: "Slew rate")

#important[If the sine needs a steeper slope than 0.5 V/µs, the output can only climb in straight lines: it becomes a triangle and gets smaller.]

== FFT
The FFT (fast Fourier transform) turns a time signal into a spectrum. The oscilloscope does this with its Math channel. A clean sine gives one line. A triangle (from slew-rate limiting) gives extra lines at the odd multiples 3f, 5f, … with heights 1/9, 1/25, … of the first line:

#draw(width: 12cm, $ "triangle" = 8 / pi^2 dot (sin(omega t) - 1/9 sin(3 omega t) + 1/25 sin(5 omega t) - dots) $)

#interactive("interactive/el2-lab3-opamp.html?part=channel", title: "FFT")

#important[Compare channel 1, channel 40 and the "50 %" channel. Smaller line at f = less gain. Extra lines = the shape is distorted.]

= Prep tasks
The lab sheet asks you to prepare three parts at home, before the lab. For each question below you first see what the sheet asks, then the answer and why.

== Part 1: Input and output
In Part 1 you describe the signal that comes in and decide how it must be changed for the ADC.

+ *Write the first three and the last three channels as equations.* \
  Put c = 0, 1, 2 and c = 37, 38, 39 into equation 1. Every channel is a 50 mV sine, only the frequency changes: \
  `v1 = 50 mV · sin(2π · 1 kHz · t)`, `v2` at 11 kHz, `v3` at 21 kHz, and `v38` at 371 kHz, `v39` at 381 kHz, `v40` at 391 kHz.
+ *What is the bandwidth of all channels together?* \
  Bandwidth = highest frequency − lowest frequency = 391 kHz − 1 kHz = *390 kHz*.
+ *How can one voltage source in the simulation go through all channels?* \
  The channels never overlap, so you can test them one after the other. In LTspice use one SINE source with frequency `{1k + c*10k}` and the command `.step param c 0 39 1`. LTspice then runs the circuit 40 times, once per channel.
+ *How can one function generator make the signal for all channels?* \
  The same idea: set one channel at a time by changing only the frequency. Or use the generator's Sweep mode from 1 kHz to 391 kHz.
+ *How must the signal be amplified for the ADC (0 … 1 V)? Is an offset needed?* \
  The input swings 100 mV (−50 … +50 mV), the ADC needs 1 V, so the gain is *10*. Yes, an offset of *+0.5 V* is needed, because the ADC cannot read negative voltages (see Step 1).

#important[Input ±50 mV → output 0 … 1 V: gain 10, offset +0.5 V.]

== Part 2: Summing amplifier
In Part 2 you choose the resistor values for the summing amplifier and prove that they work. The full design is in Amplifier design.

+ *Choose resistors for the signal gain.* \
  R1 = 1 kΩ (our choice) and R5 = 10 × R1 = 10 kΩ, so the gain is *−10* (see Step 3).
+ *Choose a resistor for the offset.* \
  U2 = −15 V from the supply (it must be negative), so R2 = 300 kΩ (see Step 3).
+ *Prove with equation 2 that the values are right at the limits.* \
  U1 = +50 mV gives 0 V and U1 = −50 mV gives 1 V: both ends land on the ADC limits (see Step 4).
+ *Have a working simulation ready.* \
  Build the same circuit in LTspice with the 741 model and check the output for channel 1 before the lab.

#tip[The output sine is upside down (the gain is −10). That is fine: a sine looks the same, only shifted in time. 300 kΩ is a standard (E24) resistor value.]

== Part 3: Limits
In Part 3 you find out where the 741 is too slow, in theory now and later in the lab. The answers below come from a simple model (GBW 1 MHz, SR 0.5 V/µs), so check them in the simulation and in the lab.

#table(
  columns: 2,
  [Question from the sheet], [Expected answer and why],
  [Which op-amp parameters matter for high frequencies?], [The gain-bandwidth product (GBW) and the slew rate (SR), see Limits of the 741.],
  [What does the slew rate describe?], [The fastest the output voltage can change: 0.5 V/µs for the 741.],
  [Max output frequency if you only look at the slew rate? Which channel?], [`f_max = SR / (2π · 0.5 V) ≈ 159 kHz`. Channel 16 (151 kHz) is the last one below.],
  [At which channel is the output 50 % of a low-frequency input?], [Gain falls to 50 % at `√3 · f_c ≈ 158 kHz`, so about channel 17 (161 kHz).],
  [What is the gain of the last channel? What does the output look like?], [`10 / √(1 + (391/91)²) ≈ 2.3` instead of 10 (about 23 %). In the model it stays a sine, just smaller. Check on the scope.],
  [Low pass, high pass or band pass? Why?], [Low pass: high channels get smaller. The reason is the limited GBW (and the slew rate).],
  [Compare the FFT of the first, the last and the 50 % channel.], [Clean sine = one line at f. Smaller line = less gain. Extra lines at 3f, 5f = distorted shape.],
  [Which op-amp would amplify all channels the same?], [GBW much more than 11 × 391 kHz ≈ 4.3 MHz and SR much more than 1.2 V/µs, for example OPA1611 (40 MHz, 27 V/µs).],
)

#warning[The real 741 can behave worse than this model. Write down what you really see and explain the difference.]

= Lab steps
The four steps from the lab sheet: generate, measure, amplify, document.

== Generate the signal
First make one CB channel with the function generator and check it on the oscilloscope.

+ Function generator (Agilent 33210A): Sine, 1 kHz, amplitude 100 mVpp (= 50 mV peak), offset 0 V.
+ Set the generator output to *High Z* (Utility → Output Setup). Otherwise it expects a 50 Ω load and the real voltage is twice what the display shows.
+ Check on the oscilloscope (CH1) that the input really is 50 mV peak.
+ To change the channel, only change the frequency: `fn = 1 kHz + (n − 1) · 10 kHz`.

#tip[Write down the real input amplitude for every channel. The gain is output ÷ input, so a wrong input gives a wrong gain.]

== Build the amplifier
Then build the summing amplifier from Part 2 and test it step by step: first without signal, then with signal.

+ Build the summing amplifier on the breadboard: 741, R1 = 1 kΩ, R2 = 300 kΩ, R5 = 10 kΩ, + input to ground.
+ Supply: +15 V to pin 7, −15 V to pin 4, ground in the middle. U2 = −15 V comes from the same supply.
+ First test without signal: the output must be about +0.5 V DC. Measure it with the multimeter (METRA HIT 26S).
+ Then connect the generator (channel 1). The output must swing between about 0 V and 1 V.

#warning[Check pin 4 and pin 7 before you switch on. Swapped supply pins can destroy the 741.]

== Measure the signal
Now go through the channels and measure how much of the signal comes out. This answers the questions of Part 3.

+ Oscilloscope (MDO3012): CH1 = input (generator), CH2 = output `uA`. Trigger on CH1.
+ For each channel: read the amplitude of CH1 and CH2 (Measure → Peak-to-peak), and write down the output amplitude in % of channel 1.
+ Go through the channels and find the one where the output is 50 % of channel 1.
+ For channel 1, channel 40 and the 50 % channel: save a screenshot of the time signal, then turn on Math → FFT on CH2 and save the spectrum too.

== Document everything
At the end, collect everything for the report, so measurement and simulation can be compared.

+ Table: channel n, frequency, input amplitude, output amplitude, gain, % of channel 1.
+ Plot the gain against the channel frequency (log axis) and mark the 50 % channel.
+ Put the measured and the LTspice results next to each other: 50 % channel, gain of channel 40, signal shape, FFT.
+ Explain the differences (GBW, slew rate, real resistor values, measurement).

= Quick reference

#table(
  columns: 2,
  [Idea], [Formula or rule],
  [Channel frequency], [`f(n) = 1 kHz + (n − 1) · 10 kHz`],
  [Bandwidth of all channels], [`391 kHz − 1 kHz = 390 kHz`],
  [Gain and offset], [`u_out = G · u_in + U_off`],
  [Summing amplifier], [`uA = −R5 · (U1/R1 + U2/R2)`],
  [Offset from the DC input], [`−(R5/R2) · U2`],
  [Noise gain], [`1 + R5 / (R1 ∥ R2)`],
  [Bandwidth from GBW], [`f_c ≈ GBW / noise gain`],
  [Gain above f_c], [`|G(f)| = G / √(1 + (f / f_c)²)`],
  [Slope a sine needs], [`2π · f · amplitude`],
  [Slew-rate limit], [`f_max = SR / (2π · amplitude)`],
  [ADC resolution], [`LSB = range / 2^N`],
)
