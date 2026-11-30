#import "/.inkycap/notebox.typ": *
#import "../lib/wiki.typ": *

#show: wiki-page.with(
  title: "Microcontroller Basics",
  categories: ("MCU Basics",),
  created: "2026-11-08",
)

#toc()

= Conversion from Binary to Hexadecimal

#important[*One hexadecimal digit is four binary digits.*]
\
Why do we need Hexaecimal number? One hexadecimal number can represent 4bits, 
#table(
columns: (auto, auto),
  [0x], [0b],
  [0], [0000],
  [1], [0001],
  [2], [0010],
  [3], [0011],
  [4], [0100],
  [5], [0101],
  [6], [0110],
  [7], [0111],
  [8], [1000],
  [9], [1001],
  [A], [1010],
  [B], [1011],
  [C], [1100],
  [D], [1101],
  [E], [1110],
  [F], [1111],
)

This allows you to easily convert hex numbers to binary one digit at a time, as you can see in the following example.

```
                  A    4    1    3    F
(0x) A413F ↔ (0b) 1010 0100 0001 0011 1111
```

= The Concept of a Register
\
A Microprocessor is very small but also a very huge and complicated machine. *To control its
many different functions, we can use registers.* It is a memory spot whose bits control hardware. So if you chnage the values in this memory, turns in magic, hardware changes.

Each register is 32 bits long (for this processor).
Depending on the register, setting a bit to 1 or 0 can have different functionalities. As an
analogy, you can think of a register as a set of 32 switches, and each switch has a specific
function.
\
In the datasheet of the processor (and in the lecture slides too), you will come across pages like
these:
#image("/assets/image.png")
As you can see, the register has 32 bit, but *only the first 8 bit are actually usable*. Here, *setting
one of the bits to 1 *tells the processor to *switch on (enable) the digital function* of the
corresponding GPIO-pin. Try to have a look at the screenshot above and understand how to
read and extract the given information.
Also, notice how the numbering for the bits start at number #0. So the 1st bit is bit number #0,
the 6th bit is number #5 and so on.

= Bit Manipulation (using Registers)
\
For this section, please recap the functions, truth tables etc. of the OR and AND (and NOT)
operations.

There are two ways to write a value to a register (or any other variable). 


1. You can overwrite the whole register / memory with a new value.  This is the easy way, using the ‘ = ’ Operator. The following line enables the pins 0 – 3 of GPIO Port N. All other Pins are disabled.
2. Set additional bits in the register, without overwriting the original value or if you want to change just one of the bits, you have to use bitwise operations. 



= Bit Masking
\

= Polling vs. Interrupt
#table(
  columns: (auto, auto, auto),
  [], [Polling], [Interrupt],
  [Who checks?], [The CPU, again and again], [The hardware tells the CPU],
  [Code], [Simple], [More setup],
  [CPU time], [Wasted on checks that find nothing], [CPU is free until something happens],
  [Reaction], [Can be late if the loop is slow], [Fast],
)
