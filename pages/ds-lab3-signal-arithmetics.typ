#import "/.inkycap/notebox.typ": *
#import "../lib/wiki.typ": *
#import "@preview/cetz:0.3.4"
#import "@preview/fletcher:0.5.8": diagram, node, edge

// block and arrow helpers for cetz diagrams
#let blk(pos, name, body, w: 3, h: 1.3, fill: none, stroke: black) = {
  let (x, y) = pos
  cetz.draw.rect((x - w / 2, y - h / 2), (x + w / 2, y + h / 2), name: name, fill: fill, stroke: 0.6pt + stroke)
  cetz.draw.content(name, body)
}
#let arr(a, b) = cetz.draw.line(a, b, mark: (end: ">", fill: black), stroke: 0.6pt)
#let arr2(a, b) = cetz.draw.line(a, b, mark: (start: ">", end: ">", fill: black), stroke: 0.6pt)

#show: wiki-page.with(
  title: "DS Lab 3: Signal arithmetics",
  categories: ("Lab notes",),
  created: "2026-11-30",
)

// VHDL highlighting (Typst has no built-in VHDL syntax)
#set raw(syntaxes: "/lib/vhdl.sublime-syntax")

Interactive notes for the HAW lab *Digital Systems, 3rd lab* "Signal arithmetics": add, subtract, scale and multiply the two audio channels of the CODEC on the FPGA, and see what happens when a result does not fit in 16 bits.

#toc()

= The big picture
We keep the CODEC interface from the last lab and replace the old datapath with the new channel arithmetics. It has two units: one for the left output and one for the right output. Each unit gets *both* input channels L and R, and its own IOM board.

#draw(width: 15cm, text(9pt, diagram(
  spacing: (14mm, 12mm),
  node-stroke: 0.6pt,
  node-corner-radius: 4pt,
  node-inset: 7pt,
  edge-stroke: 0.8pt,

  // group labels
  node((1, -0.6), text(weight: "bold")[CODEC], stroke: none),
  node((2.5, -0.6), text(weight: "bold")[FPGA], stroke: none),

  // blocks
  node((0, 0), [Function \ generators], name: <fg>),
  node((1, 0), [ADC], name: <adc>, fill: rgb("#e1f5ee")),
  node((2, 0), [SIPO], name: <sipo>, fill: rgb("#eeedfe")),
  node((3, 0.5), [Channel arithmetics \ left unit + right unit \ _(new code)_], name: <au>, fill: rgb("#faece7")),
  node((2, 1), [PISO], name: <piso>, fill: rgb("#eeedfe")),
  node((1, 1), [DAC], name: <dac>, fill: rgb("#e1f5ee")),
  node((0, 1), [Oscilloscope], name: <scope>),
  node((4.3, 0.5), [IOM board 1 → left unit \ IOM board 2 → right unit], name: <iom>),

  // dashed boxes around CODEC and FPGA parts
  node(enclose: (<adc>, <dac>), stroke: (paint: gray, dash: "dashed"), inset: 8pt, snap: false),
  node(enclose: (<sipo>, <au>, <piso>), stroke: (paint: gray, dash: "dashed"), inset: 8pt, snap: false),

  // arrows
  edge(<fg>, <adc>, "-|>", [L, R]),
  edge(<adc>, <sipo>, "-|>", [1 bit]),
  edge(<sipo>, <au>, "-|>", [L, R \ 16-bit]),
  edge(<au>, <piso>, "-|>", [Y left, Y right]),
  edge(<piso>, <dac>, "-|>", [1 bit]),
  edge(<dac>, <scope>, "-|>", [L, R]),
  edge(<iom>, <au>, "<|-|>", [switches \ status]),
)))

Now we zoom into the orange block. Everything below runs inside the FPGA, and the FPGA has two copies of it. Inside one unit the data goes through four stages: the operation makes Y′, the 16-bit limit wraps or saturates it, the gain scales it, and a register stores it.

#draw(width: 15cm, text(9pt, diagram(
  spacing: (8mm, 9mm),
  node-stroke: 0.6pt,
  node-corner-radius: 4pt,
  node-inset: 7pt,
  edge-stroke: 0.8pt,

  // inputs, outputs and control lines (no box)
  node((0, 0), [L, R], name: <in>, stroke: none),
  node((5, 0), [Y], name: <y>, stroke: none),
  node((1, -1.4), [`op` (3 bits)], name: <c-op>, stroke: none),
  node((2, -1.4), [`sat` (1 bit)], name: <c-sat>, stroke: none),
  node((3, -1.4), [`gain` (2 bits)], name: <c-gain>, stroke: none),
  node((4, -1.4), [clk, enable], name: <c-reg>, stroke: none),
  node((2, 1), [`P_Sat`, `N_Sat`], name: <st>, stroke: none),

  // the four stages
  node((1, 0), [Operation \ L+R, L−R, …], name: <op>, fill: rgb("#faece7")),
  node((2, 0), [16-bit limit \ roll-over / saturate], name: <lim>, fill: rgb("#faece7")),
  node((3, 0), [*GU*: Gain \ ×1, ×2, ×0.5, ×0.25], name: <gain>, fill: rgb("#faece7")),
  node((4, 0), [Register], name: <reg>, fill: rgb("#eeedfe")),

  // group label
  node((2.5, -2.0), text(weight: "bold")[FPGA: one channel arithmetics unit (used twice)], stroke: none),
  node((1.5, -0.62), [*AU*], stroke: none),

  // dotted box: the AU of Fig. 2 = operation + 16-bit limit
  node(enclose: (<op>, <lim>), stroke: (paint: gray, dash: "dotted"), inset: 4pt, snap: false),
  // dashed box around one unit
  node(enclose: (<op>, <lim>, <gain>, <reg>), stroke: (paint: gray, dash: "dashed"), inset: 8pt, snap: false),

  // data
  edge(<in>, <op>, "-|>"),
  edge(<op>, <lim>, "-|>", [Y′]),
  edge(<lim>, <gain>, "-|>"),
  edge(<gain>, <reg>, "-|>"),
  edge(<reg>, <y>, "-|>"),
  // control and status
  edge(<c-op>, <op>, "-|>"),
  edge(<c-sat>, <lim>, "-|>"),
  edge(<c-gain>, <gain>, "-|>"),
  edge(<c-reg>, <reg>, "-|>"),
  edge(<lim>, <st>, "-|>"),
)))

Fig. 2 of the lab sheet (below) shows the same unit: AU (Arithmetic Unit) = Operation + 16-bit limit, GU (Gain Unit) = Gain, yellow block = register. `Enable_AGU` = `enable`, and a number on a line = how many bits it has.

Think of one unit as a *calculator for audio signals*: L and R come in, the result goes out. The IOM switches are its buttons. Click through them:

#interactive("interactive/ds-lab3-signal-arithmetics.html?part=settings", title: "The four settings")

Example (Lab Task 2.2 B): operation = L + R, saturation = 1, gain = ×1. Turn up both generators until L + R is too big: the output gets flat tops, and the `P_Sat` LED is on exactly while the top is flat.

#figure(image("/assets/ds-lab3-channel-arithmetics.png", width: 100%))

#important[Two units, each with both inputs L and R. Operation → 16-bit limit → gain → register. Each unit has its own IOM board for switches and status.]

= The 16-bit limit
*Goal:* know what the 16-bit limit stage does when a result is too big, so you can set the `sat` switch, write the VHDL for it (Prep Task 1) and explain the spikes and flat tops on the scope (Lab Task 2.2 B).

== Signed 16-bit numbers
First we need to know where 16 bits end, because "too big" means "outside this range". The CODEC sends every sample as a 16-bit number in two's complement (the lab sheet says so), and in VHDL we store it as `signed(15 downto 0)`. In two's complement the top bit (`b15`, the sign bit) counts *negative*:

#draw(width: 12cm, $ "value" = -2^15 dot b_15 + sum_(i=0)^(14) 2^i dot b_i $)

- `b15`: the sign bit. If it is 1, the number is negative.
- `b0 … b14`: the normal bits, worth 1, 2, 4, … 16384.

So 16 bits can only hold this range:

#draw(width: 12cm, $ "smallest" = -2^15 = -32768 quad quad "largest" = 2^15 - 1 = 32767 $)

Think of the numbers as a wheel: counting up from 32767 does not give 32768, it gives −32768. Try +1 at "Largest".

#interactive("interactive/ds-lab3-signal-arithmetics.html?part=bits", title: "Two's complement")

#important[16 bits signed = −32768 … 32767. After the largest number comes the smallest one: the wheel goes round.]

== Roll-over (sat = 0)
This is what happens when we do nothing: an overflow. An overflow happens when the true result of a calculation is outside −32768 … 32767. The hardware keeps only the lowest 16 bits, so the result goes round the wheel. This is called *roll-over* (wrap-around), and it is the "no saturation" mode of the lab.

Example: L = 30000 and R = 10000, both fit in 16 bits. Their sum does not:

#draw(width: 12cm, $ "true sum" = 30000 + 10000 = 40000 > 32767 $)

The 16-bit result is the true sum minus one full turn of the wheel (2#super[16] = 65536):

#draw(width: 12cm, $ "16-bit result" = "true sum" - 2^16 = 40000 - 65536 = -25536 $)

Check: −25536 is inside −32768 … 32767, and adding one turn back gives the true sum:

#draw(width: 12cm, $ -25536 + 65536 = 40000 $)

#important[Overflow = the result jumps to the other end of the range. A big positive sum turns into a big negative number. On the scope this is a sharp jump.]

== Saturation (sat = 1)
Saturation is the safer answer to overflow: if the result is too big, take the largest number instead; if it is too small, take the smallest. The result stops at the edge, like an amplifier that clips.

#draw(width: 12cm, $ Y' = cases(32767 & "if the true result" > 32767, -32768 & "if the true result" < -32768, "true result" & "otherwise") $)

Check with the same example: the true sum 40000 is bigger than 32767, so

#draw(width: 12cm, $ Y' = 32767 quad "and" quad P_"Sat" = 1 $)

The two status bits show when this happens: `P_Sat` = 1 while the top is cut (positive saturation), `N_Sat` = 1 while the bottom is cut (negative saturation). Change the input size and the mode, and watch Y′ and the status bits.

#interactive("interactive/ds-lab3-signal-arithmetics.html?part=overflow", title: "Overflow and saturation")

#tip[To find out if a sum overflows, calculate it with *one more bit* (17 bits). In 17 bits L + R can never overflow, so you can compare the result with 32767 and −32768 and then go back to 16 bits.]

#important[Roll-over: the result jumps to the other side. Saturation: the result stays flat at 32767 or −32768, and `P_Sat` or `N_Sat` is 1 for exactly that time.]

= The gain stage
*Goal:* build the gain stage (×1, ×2, ×0.5, ×0.25) without a multiplier, and know when ×2 overflows (Prep Task 1, Lab Task 2.2 A).

== Gain by shifting
The gain unit multiplies by 2, 0.5 or 0.25. All three are powers of two, so we do not need a multiplier: shifting the bits is enough. Shifting left by one bit doubles the number, shifting right by n bits divides it by 2#super[n]:

#draw(width: 12cm, $ Y = Y' dot 2^(-n) quad quad n = 1 "gives" times 0.5, quad n = 2 "gives" times 0.25 $)

For negative numbers the shift right must copy the sign bit into the free places on the left. This is an *arithmetic* shift. `shift_right` does this by itself for the type `signed`. Example: −8 shifted right by one bit:

#draw(width: 12cm, $ underbrace(1111 space 1111 space 1111 space 1000, -8) quad -> quad underbrace(1111 space 1111 space 1111 space 1100, -4) $)

Check: −8 × 0.5 = −4. If a 0 came in from the left instead, the result would be +32764: wrong sign.

#interactive("interactive/ds-lab3-signal-arithmetics.html?part=shift", title: "Arithmetic shift")

#warning[×2 can overflow too: 20000 × 2 = 40000 does not fit. Decide if your saturation also covers the gain, and write it in your report. Shift right rounds down: −1 × 0.5 gives −1, 5 × 0.5 gives 2.]

#important[Gain = shift. Left = ×2, right = ×0.5 or ×0.25. For `signed`, `shift_right` keeps the sign.]

= The multiply operation
*Goal:* understand what `op` = `111`, `(L·R)>>15`, calculates, so you can write it in VHDL (Prep Task 1) and predict the scope picture (Lab Task 2.2 C).

== Multiply as fractions
For the multiply mode we read every 16-bit sample as a fraction between −1 and almost +1 (this is called the Q15 format):

#draw(width: 12cm, $ "fraction" = "16-bit number" / 2^15 = "16-bit number" / 32768 $)

Two 16-bit numbers multiplied give a 32-bit product (in VHDL, `L * R` of two `signed(15 downto 0)` is `signed(31 downto 0)`). To get a fraction back, divide by 2#super[15], which is a shift right by 15 bits:

#draw(width: 12cm, $ Y' = (L dot R) / 2^15 = (L dot R) >> 15 $)

Example: L = R = 16384, which is 0.5 as a fraction:

#draw(width: 12cm, $ Y' = (16384 dot 16384) / 32768 = 268435456 / 32768 = 8192 $)

Check: 8192 / 32768 = 0.25, and 0.5 × 0.5 = 0.25. The largest product also fits:

#draw(width: 12cm, $ (32767 dot 32767) / 32768 = 32766 <= 32767 $)

The only case that does not fit is −32768 × −32768 (that is −1 × −1 = +1, but +1 is not in the range). The lab sheet says to ignore saturation for the multiply.

#interactive("interactive/ds-lab3-signal-arithmetics.html?part=multiply", title: "Fixed-point multiply")

#important[`(L·R)>>15` = multiply two fractions. The product is always smaller than each input, so the output signal is smaller. Two waves with close frequencies give a pattern that repeats with the difference frequency.]

= Prep Task 1: Channel arithmetics
Task 1 builds one unit on its own and tests it in simulation. Each part below is one point of the lab sheet: first what the sheet asks, then our answer.

== Control vector codes
*Sheet: decide on the coding for the Operation and Gain control vectors, and write it down as a table.*

The lab sheet leaves the codes to us, so this is our choice: 3 bits choose the operation, 1 bit the saturation, 2 bits the gain. The columns follow the data path: operation, then 16-bit limit, then gain. Pass-through comes first, so all switches at 0 means "Y = L, no change":

#table(
  columns: 6,
  [`op`], [Operation Y′], [`sat`], [16-bit limit], [`gain`], [Gain Y],
  [`000`], [L], [`0`], [roll-over], [`00`], [Y′ × 1],
  [`001`], [R], [`1`], [saturation], [`01`], [Y′ × 2],
  [`010`], [−L], [], [], [`10`], [Y′ × 0.5],
  [`011`], [−R], [], [], [`11`], [Y′ × 0.25],
  [`100`], [L + R], [], [], [], [],
  [`101`], [L − R], [], [], [], [],
  [`110`], [R − L], [], [], [], [],
  [`111`], [`(L·R)>>15`], [], [], [], [],
)

#important[Our codes: `op` 000 … 111, `sat` 0 or 1, `gain` 00 … 11. All zeros = pass-through, so a board with all switches off just passes the signal.]

== Switch diagram
*Sheet: make a diagram of the control lines on the IOM switches. Use one IOM board per unit, and one of them also carries the overall enable.*

There are *two separate IOM boards*: board 1 sets the left unit, board 2 sets the right unit (the lab sheet asks for this). On each board the switches `SW0` to `SW5` carry these 6 bits, in the same order on both boards. In the XDC file, switch `SWn` is the pin `IOM_IN[n]` and LED `LEDn` is `IOM_OUT[n]`. That makes it easy to check: the same switch does the same thing on both boards.

#draw(width: 15cm, text(8.5pt, cetz.canvas(length: 0.95cm, {
  import cetz.draw: *
  set-style(mark: (fill: black))

  // IOM board with switches and LEDs
  rect((0, 0), (15.4, 2.4), stroke: 0.6pt)
  content((7.7, 2.6), [*IOM board* (the same layout on board 1 and board 2)], anchor: "south")
  let sx = (0.9, 2.2, 3.5, 4.8, 6.1, 7.4)
  for (i, x) in sx.enumerate() {
    rect((x - 0.45, 1.05), (x + 0.45, 1.95), stroke: 0.6pt)
    content((x, 1.5), [SW#i])
  }
  content((8.6, 1.5), [SW6–8 \ unused])
  rect((9.35, 1.05), (10.25, 1.95), stroke: 0.6pt)
  content((9.8, 1.5), [SW9])
  let lx = (11.2, 12.8, 14.4)
  for (i, x) in lx.enumerate() {
    circle((x, 1.4), radius: 0.35, stroke: 0.6pt)
    content((x, 2.05), [LED#i])
  }

  // FPGA unit
  rect((0, -4.2), (15.4, -2.6), stroke: 0.6pt)
  content((7.7, -4.35), [*FPGA: channel arithmetics unit* (board 1 → left unit, board 2 → right unit; \* = board 1 only)], anchor: "north")

  // switches -> unit
  for x in sx { line((x, 1.05), (x, -2.6), mark: (end: ">"), stroke: 0.6pt) }
  line((9.8, 1.05), (9.8, -2.6), mark: (end: ">"), stroke: 0.6pt)
  // unit -> LEDs
  for x in lx { line((x, -2.6), (x, 1.05), mark: (end: ">"), stroke: 0.6pt) }

  // signal names inside the unit
  content((2.2, -3.1), [`op` (3 bits)])
  content((2.2, -3.7), [SW2 SW1 SW0])
  content((4.8, -3.1), [`sat`])
  content((6.75, -3.1), [`gain` (2 bits)])
  content((6.75, -3.7), [SW5 SW4])
  content((9.8, -3.1), [`enable`\*])
  content((11.2, -3.1), [heartbeat\*])
  content((12.8, -3.1), [`P_Sat`])
  content((14.4, -3.1), [`N_Sat`])

  // bit numbers on the lines
  for (i, x) in sx.slice(0, 3).enumerate() { content((x + 0.12, -0.8), [bit #i], anchor: "west") }
  for (i, x) in sx.slice(4, 6).enumerate() { content((x + 0.12, -0.8), [bit #i], anchor: "west") }
})))

Click the switches to see which operation and gain they set:

#interactive("interactive/ds-lab3-signal-arithmetics.html?part=control", title: "Control vectors")

#important[`SW2 SW1 SW0` = operation, `SW3` = saturation, `SW5 SW4` = gain. All switches at 0 = pass-through. Same layout on both boards.]

== VHDL model
*Sheet: design a VHDL model that does the operation, the gain and the output register. Two instances are needed: one for the left and one for the right CODEC output.*

We write the unit in the same structure as the professor's ALU template: one process per block of Fig. 2. The AU process calculates Y′ and the flags, the GU process shifts it, and the output register stores it. The code below is our own version for this lab. The template itself is not copied here, because it may not be shared.

The template's trick for the 16-bit limit: calculate in 17 bits (one bit more than the inputs), then look at the *top two bits*. If they are equal, the result fits in 16 bits. If they are different, it overflowed, and the top bit says which way: 1 = too negative, 0 = too positive.

#draw(width: 12cm, $ 30000 + 10000 = 40000 = underbrace(0 space 1, "different") space 001 space 1100 space 0100 space 0000 quad => quad "too positive" $)

```vhdl
library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity channel_arithmetics is
  generic(data_width : natural := 16);
  port(
    clk_in  : in  std_logic;
    reset_n : in  std_logic;
    enable  : in  std_logic;                        -- SW9 on board 1
    L, R    : in  signed(data_width-1 downto 0);    -- samples from the SIPO
    op      : in  std_logic_vector(2 downto 0);     -- SW2 SW1 SW0
    sat     : in  std_logic;                        -- SW3
    gain    : in  std_logic_vector(1 downto 0);     -- SW5 SW4
    Y       : out signed(data_width-1 downto 0);    -- to the PISO
    P_Sat   : out std_logic;                        -- LED1
    N_Sat   : out std_logic                         -- LED2
  );
end entity;

architecture rtl of channel_arithmetics is
  -- operation codes (our table in Control vector codes)
  constant OP_L    : natural := 0;   -- Y' = L
  constant OP_R    : natural := 1;   -- Y' = R
  constant OP_NEGL : natural := 2;   -- Y' = -L
  constant OP_NEGR : natural := 3;   -- Y' = -R
  constant OP_ADD  : natural := 4;   -- Y' = L + R
  constant OP_LMR  : natural := 5;   -- Y' = L - R
  constant OP_RML  : natural := 6;   -- Y' = R - L
  constant OP_MUL  : natural := 7;   -- Y' = (L*R)>>15, no saturation

  constant MAX_VAL : signed(data_width-1 downto 0) := ('0', others => '1');  -- 32767
  constant MIN_VAL : signed(data_width-1 downto 0) := ('1', others => '0');  -- -32768

  signal au_out : signed(data_width-1 downto 0);    -- Y' (output of the AU)
  signal gu_out : signed(data_width-1 downto 0);    -- output of the GU
  signal p_flag, n_flag : std_logic;
begin

  -- AU: operation + 16-bit limit (combinational, needs VHDL-2008 for "all")
  AU: process(all)
    variable sum  : signed(data_width downto 0);      -- 17 bits: one bit more
    variable prod : signed(2*data_width-1 downto 0);  -- 32 bits for L*R
  begin
    p_flag <= '0';
    n_flag <= '0';
    -- 1. operation, in 17 bits
    case to_integer(unsigned(op)) is
      when OP_L    => sum :=  resize(L, data_width+1);
      when OP_R    => sum :=  resize(R, data_width+1);
      when OP_NEGL => sum := -resize(L, data_width+1);
      when OP_NEGR => sum := -resize(R, data_width+1);
      when OP_ADD  => sum :=  resize(L, data_width+1) + resize(R, data_width+1);
      when OP_LMR  => sum :=  resize(L, data_width+1) - resize(R, data_width+1);
      when OP_RML  => sum :=  resize(R, data_width+1) - resize(L, data_width+1);
      when others  => sum := (others => '0');         -- OP_MUL: done below
    end case;
    -- 2. 16-bit limit: top two bits equal = the result fits
    if sum(data_width) = sum(data_width-1) or sat = '0' then
      au_out <= sum(data_width-1 downto 0);           -- fits, or roll-over
    elsif sum(data_width) = '1' then
      au_out <= MIN_VAL;                              -- negative saturation
      n_flag <= '1';
    else
      au_out <= MAX_VAL;                              -- positive saturation
      p_flag <= '1';
    end if;
    -- multiply: keep bits 30 .. 15 of the product = (L*R)>>15
    if to_integer(unsigned(op)) = OP_MUL then
      prod := L * R;
      au_out <= prod(2*data_width-2 downto data_width-1);
      p_flag <= '0';
      n_flag <= '0';
    end if;
  end process;

  -- GU: gain by arithmetic shift
  GU: process(all)
  begin
    case gain is
      when "00"   => gu_out <= au_out;                   -- x 1
      when "01"   => gu_out <= shift_left(au_out, 1);    -- x 2 (can overflow)
      when "10"   => gu_out <= shift_right(au_out, 1);   -- x 0.5
      when others => gu_out <= shift_right(au_out, 2);   -- x 0.25
    end case;
  end process;

  -- output register: stores Y and the flags on the clock edge
  out_reg: process(clk_in)
  begin
    if rising_edge(clk_in) then
      if reset_n = '0' then
        Y     <= (others => '0');
        P_Sat <= '0';
        N_Sat <= '0';
      elsif enable = '1' then
        Y     <= gu_out;
        P_Sat <= p_flag;
        N_Sat <= n_flag;
      end if;
    end if;
  end process;

end architecture;
```

What we changed compared with the template:

- *Saturation switch:* the template always saturates. Here `or sat = '0'` lets the result roll over when the switch is off.
- *Two flags:* one saturation flag became `P_Sat` and `N_Sat`.
- *Operations:* copy and negate for both L and R, plus R − L. A negate of −32768 gives +32768, which does not fit: the 17-bit check catches it and saturates (or rolls over).
- *Gain:* the template's barrel shifter only shifts right. We also need ×2, so we use `shift_left` and `shift_right` from `numeric_std`. Both keep the sign for `signed`.
- *Types:* L, R and Y are `signed`. In the top level, convert the SIPO output with `signed(...)` and the result for the PISO with `std_logic_vector(...)`.

#warning[`process(all)` needs VHDL-2008. In Vivado set it in the file properties, and on EDA Playground choose a VHDL-2008 simulator option.]

#important[Three processes, one per block of Fig. 2: AU (17 bits, check the top two bits), GU (shift), output register (clock + enable). The top level uses this entity twice.]

== Stimuli file
*Sheet: generate reasonable stimuli data with Octave, Matlab or Python and export it to a text file.*

The testbench reads its input samples from this file, so the same test signals can be used again for the complete circuit (Prep Task 2). Each line holds one L value and one R value. The amplitudes (20000) are chosen so that L + R overflows sometimes, so the file tests both modes:

```python
import numpy as np
fs = 48828                         # CODEC sample rate: 100 MHz / 2048
n  = np.arange(200)                # 200 samples
L  = np.round(20000 * np.sin(2*np.pi*1000*n/fs))                 # 1 kHz sine
R  = np.where(np.sin(2*np.pi*700*n/fs) >= 0, 20000, -20000)       # 700 Hz square
np.savetxt("stimuli.txt", np.column_stack([L, R]), fmt="%d")
```

#important[Different shapes and frequencies on L and R show which input is where. 20000 + 20000 = 40000 tests the overflow.]

== Testbench
*Sheet: design a VHDL testbench that imports the stimuli file and applies it to the model. Go through all operations and gain factors with the complete data set, again and again.*

The testbench reads the stimuli file with `std.textio` and goes through every saturation mode, gain and operation, and each time through the whole file:

```vhdl
-- in the testbench: use std.textio.all;
stim : process
  file f      : text;
  variable ln : line;
  variable a, b : integer;
begin
  for s in 0 to 1 loop                         -- roll-over, saturation
    for g in 0 to 3 loop                       -- every gain
      for o in 0 to 7 loop                     -- every operation
        if s = 1 then sat <= '1'; else sat <= '0'; end if;
        gain <= std_logic_vector(to_unsigned(g, 2));
        op   <= std_logic_vector(to_unsigned(o, 3));
        file_open(f, "stimuli.txt", read_mode);
        while not endfile(f) loop
          readline(f, ln);
          read(ln, a); read(ln, b);            -- one L and one R per line
          L <= to_signed(a, 16);
          R <= to_signed(b, 16);
          wait until rising_edge(clk_in);
        end loop;
        file_close(f);
      end loop;
    end loop;
  end loop;
  wait;                                        -- done
end process;
```

#tip[On EDA Playground add `stimuli.txt` as an extra file with the "+" tab next to the code, and paste the numbers into it. Set the analog view of L, R and Y in the wave viewer: then you see sine waves instead of numbers.]

#important[Python makes the numbers, a text file carries them, `textio` reads them. Three loops (sat, gain, op) around one file loop test every mode.]

== Simulation
*Sheet: simulate the model and be prepared to show your results in the lab, for example on EDA Playground.*

Look at the waves and check a few samples by hand:

- L = 20000, R = 20000, `op` = `100` (L + R): roll-over gives 40000 − 65536 = −25536, saturation gives 32767 with `P_Sat` = 1.
- `op` = `000` with `gain` = `10`: Y must be exactly half of L.
- `op` = `111`: Y must be small where L or R is near 0.

#important[Table + switch diagram + one entity + stimuli file + file testbench + explained waves = the six graded points of Prep Task 1.]

= Prep Task 2: Complete circuit
In Task 2 you put the CODEC interface from the last lab and the two units together. Same layout: first what the sheet asks, then our answer.

== Implementation option
*Sheet: decide on an implementation option (one file, separate files with a structural top level, or a Vivado block diagram).*

Our choice: separate entities under a structural top level. The channel arithmetics unit is already its own entity from Prep Task 1 and is tested on its own, so the top level only needs two `port map` instances of it, next to the CODEC interface.

== VHDL files
*Sheet: design the VHDL files.*

Top level: clock divider, SIPO and PISO from the last lab, plus two channel arithmetics instances. Both get L and R from the SIPO. The left unit's Y goes to the left PISO input, the right unit's Y to the right PISO input. Board 1 switches go to the left unit, board 2 switches to the right unit.

== XDC files
*Sheet: prepare XDC files for the CODEC and IOM boards. Do not copy and paste: derive each pin from the right example file.*

`clk_in` and `reset_n` from the main system file, the CODEC pins from the audio connector file, and for each IOM board the file of *its* connector (for example `IOM_Conn_1.xdc` and `IOM_Conn_2.xdc`). The two boards are on different connectors, so the same `SW0` has a different pin on each board.

#warning[In the XDC, name every IOM pin after your own port (for example `op_left[0]`), not `IOM_IN[0]`. Check that each port of the top level has exactly one pin.]

== Simulation of the complete circuit
*Sheet: reuse the stimuli file and simulate the complete circuit.*

Use the testbench of the last lab that sends serial CODEC data, but take the sample values from `stimuli.txt`. Then the output of the complete circuit can be compared with the result of Prep Task 1.

#important[Structural top level, two instances, one XDC entry per port, each IOM pin taken from the file of its own connector.]

= Lab steps
In the lab you build the circuit, then test it in four configurations from simple to hard: pass-through, add and subtract, overflow, multiply.

== Connections
First connect everything as in this picture: the setup of the last lab, plus a second generator and a second IOM board.

#draw(width: 15cm, text(9pt, cetz.canvas(length: 0.85cm, {
  import cetz.draw: *
  set-style(mark: (fill: black))

  // two generators
  rect((-0.6, 0.2), (2.6, 1.4))
  content((1.0, 0.8), [*Generator 1* \ stand-alone])
  rect((-0.6, -1.4), (2.6, -0.2))
  content((1.0, -0.8), [*Generator 2* \ scope AFG out])

  // CODEC board
  rect((4.5, -1.4), (8.5, 1.6))
  content((6.5, -1.5), [CODEC board (PCM3006)], anchor: "north")
  content((4.6, 0.8), [line in L], anchor: "west")
  content((4.6, -0.8), [line in R], anchor: "west")
  content((8.4, 1.0), [line out L], anchor: "east")
  content((8.4, -1.0), [line out R], anchor: "east")

  // FPGA: name outside, connectors inside
  rect((6.0, 2.8), (9.0, 4.6))
  content((7.5, 4.7), [FPGA (Artix-7)], anchor: "south")
  content((8.0, 2.9), [conn. 3], anchor: "south")
  content((8.9, 3.7), [conn. 1], anchor: "east")
  content((6.1, 3.7), [conn. 2], anchor: "west")

  // IOM board 1 (left unit + enable)
  rect((10.2, 2.8), (14.6, 4.6))
  content((12.4, 4.7), [IOM board 1 (left)], anchor: "south")
  content((10.3, 4.2), [`SW0`–`SW5` → left unit], anchor: "west")
  content((10.3, 3.7), [`SW9` → `enable`], anchor: "west")
  content((10.3, 3.2), [`LED1`, `LED2` ← status], anchor: "west")

  // IOM board 2 (right unit)
  rect((0.6, 2.8), (5.0, 4.6))
  content((2.8, 4.7), [IOM board 2 (right)], anchor: "south")
  content((0.7, 4.0), [`SW0`–`SW5` → right unit], anchor: "west")
  content((0.7, 3.4), [`LED1`, `LED2` ← status], anchor: "west")

  // oscilloscope (4 channels)
  rect((11.5, -3.4), (15.6, 1.8))
  content((13.55, -3.5), [Oscilloscope], anchor: "north")
  content((11.6, 1.0), [ch 1: output L], anchor: "west")
  content((11.6, -1.0), [ch 4: output R], anchor: "west")
  content((11.6, -2.4), [ch 2: input L], anchor: "west")
  content((11.6, -3.0), [ch 3: input R (trigger)], anchor: "west")

  // generators -> CODEC line in
  line((2.6, 0.8), (4.5, 0.8), mark: (end: ">"))
  content((3.7, 0.95), [below $1 "V"_"pp"$], anchor: "south")
  line((2.6, -0.8), (4.5, -0.8), mark: (end: ">"))

  // inputs also to the oscilloscope (ch 2, ch 3)
  circle((3.4, 0.8), radius: 0.06, fill: black)
  line((3.4, 0.8), (3.4, -2.4), (11.5, -2.4), mark: (end: ">"))
  circle((3.0, -0.8), radius: 0.06, fill: black)
  line((3.0, -0.8), (3.0, -3.0), (11.5, -3.0), mark: (end: ">"))

  // CODEC line out -> oscilloscope (ch 1, ch 4)
  line((8.5, 1.0), (11.5, 1.0), mark: (end: ">"))
  line((8.5, -1.0), (11.5, -1.0), mark: (end: ">"))

  // CODEC <-> FPGA (connector 3)
  line((8.0, 1.6), (8.0, 2.8), mark: (start: ">", end: ">"))
  content((8.2, 2.2), [clocks, `DIN`, `DOUT`], anchor: "west")

  // FPGA <-> IOM boards (connector 1 and 2)
  line((9.0, 3.7), (10.2, 3.7), mark: (start: ">", end: ">"))
  line((5.0, 3.7), (6.0, 3.7), mark: (start: ">", end: ">"))
})))

- FPGA: connector 3 = CODEC board, connector 1 = IOM board 1 (left unit and `enable`), connector 2 = IOM board 2 (right unit). These connector numbers are an example: use the ones from your XDC files.
- Generator 1 (stand-alone) → line in L. Generator 2 (built into the oscilloscope, AFG out) → line in R. Both below 1 Vpp, 0.5 to 5 kHz.
- Oscilloscope: line out L → ch 1, line in L → ch 2, line in R → ch 3 (trigger), line out R → ch 4.
- For Lab Task 2.2 B: move ch 2 and ch 3 to `P_Sat` and `N_Sat` (`LED1` and `LED2` of the IOM board).
- Connect the signal cables only after the heartbeat LED blinks.

#important[Same setup as last lab, plus generator 2 on line in R and IOM board 2 for the right unit. The scope always sees both inputs and both outputs.]

== Build and load
First get the design onto the board and check that the clocks run (Lab Task 1).

+ Create a new RTL project in Vivado with the same settings as last time (Fig. 4 of the lab sheet). Add all VHDL and XDC files.
+ Run synthesis, implementation and bitstream, then program the FPGA.
+ Check the heartbeat LED (`LED0` on board 1). It blinks = the clock runs.
+ Press reset, set enable (`SW9` on board 1), all other switches 0 = pass-through.
+ Connect two generators: the stand-alone generator to the left input, the built-in generator of the oscilloscope to the right input. Below 1 Vpp, and a few kHz at most.
+ Check on the scope: each output looks like its input.

#warning[The CODEC samples at about 48.8 kHz. By the Nyquist rule the signal must stay below half of that (24 kHz), and the CODEC filter already cuts above about 22 kHz. Use 0.5 to 5 kHz.]

== Pass-through and delay
Now measure the delay of the whole chain, with no arithmetics at all (Lab Task 2.1, configuration A).

+ Board 1: `op` = `000` (Y′ = L). Board 2: `op` = `001` (Y′ = R). `sat` = 0, `gain` = `00` on both.
+ Use different signals: for example a 1 kHz sine, 0.6 Vpp on L and a 300 Hz square, 0.8 Vpp on R. The outputs must look like the inputs.
+ Delay: put a slow square wave (about 100 Hz) on L. CH1 = analog input, CH2 = analog output. Measure the time between an input edge and the output edge with the cursors.
+ Take screenshots of both channels and of the delay measurement.

The CODEC filters cause most of the delay. The datasheet gives the group delay of the ADC and of the DAC in sample periods:

#draw(width: 12cm, $ "delay" approx ("ADC delay" + "DAC delay") / f_s = (17.4 + 11.1) / (48.83 "kHz") approx 0.58 "ms" $)

On top come one or two frames for SIPO, register and PISO (about 20 µs each), so expect about 0.6 ms.

#important[Pass-through first. If this does not work, the arithmetics will not work either. Expected delay: about 0.6 ms.]

== Add and subtract
Next the first real arithmetics: sum and difference of a sine and a square (Lab Task 2.2 A).

+ Left input: sine. Right input: square (signal out and TTL out of one generator also works).
+ Board 1: `op` = `100` (L + R). Board 2: `op` = `101` (L − R). `sat` = 0, `gain` = `00`.
+ Expected: left output = the sine jumping up and down with the square. Right output = the same, but the jumps go the other way.
+ Take screenshots. Then change the gain to ×2, ×0.5 and ×0.25 and take one screenshot each.

#important[L + R: the sine rides on the square. L − R: the square is flipped. The gain only changes the size, not the shape.]

== Overflow and saturation
Now provoke an overflow on purpose and compare the two modes (Lab Task 2.2 B).

+ Same settings as before (L + R and L − R), `sat` = 0.
+ Slowly turn up the amplitudes until the peaks of the output jump to the other side (roll-over). Stop at a *slight* overflow. Screenshot.
+ Switch `sat` to 1 on both boards. Connect `P_Sat` and `N_Sat` (IOM outputs) to free scope channels.
+ Now the peaks must be flat, and `P_Sat` / `N_Sat` must be high exactly while the top / bottom is flat. Screenshot.

#tip[The DAC has a smoothing filter, so a roll-over jump looks like a spike with some ringing, and a flat top looks a bit rounded. That is normal.]

#important[Roll-over = spikes to the other side. Saturation = flat top and bottom, and the status bits show exactly when.]

== Multiplication
Last, the multiply mode with two signals of slightly different frequency (Lab Task 2.2 C).

+ Left input: sine from the stand-alone generator, for example 1 kHz. Right input: triangle from the scope generator, for example 1.1 kHz.
+ Board 1: `op` = `111` (`(L·R)>>15`). Board 2: `op` = `110` (R − L). `sat` = 0, `gain` = `00`.
+ Expected on the left output: a wave whose size grows and shrinks slowly, with the difference frequency (1.1 kHz − 1 kHz = 100 Hz). It is smaller than the inputs.
+ Take screenshots of both outputs. Trigger on the left input, or use a slow time base (about 2 ms/div) to see the slow pattern.

#important[Multiply = big only where both inputs are big. Close frequencies = a slow pattern at the difference frequency.]

= Quick reference

#table(
  columns: 2,
  [Idea], [Formula or rule],
  [16-bit signed range], [`−32768 … 32767`],
  [Two's complement value], [`−32768 · b15 + (rest of the bits)`],
  [Roll-over], [`result = true result ∓ 65536`],
  [Saturation], [`clip to 32767 or −32768, set P_Sat or N_Sat`],
  [Find overflow], [`calculate in 17 bits, compare with the limits`],
  [Gain ×2], [`shift_left(y, 1)` (can overflow)],
  [Gain ×0.5, ×0.25], [`shift_right(y, 1)`, `shift_right(y, 2)` (keeps the sign)],
  [Fraction (Q15)], [`fraction = number / 32768`],
  [Multiply], [`(L·R)>>15 = prod(30 downto 15)`],
  [Sample rate], [`fs = 100 MHz / 2048 ≈ 48.83 kHz`],
  [Loop-back delay], [`(17.4 + 11.1) / fs ≈ 0.58 ms` + 1 to 2 frames],
  [Control vector], [`SW2..SW0 = op`, `SW3 = sat`, `SW5..SW4 = gain`, `SW9 = enable`],
)
