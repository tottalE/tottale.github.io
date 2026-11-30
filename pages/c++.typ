#import "/.inkycap/notebox.typ": *
#import "../lib/wiki.typ": *

#show: wiki-page.with(
  title: "C++ (programming language)",
  categories: ("C Programming",),
)

*C* is a general-purpose programming language and the most common language for #wlink("embedded-systems")[embedded systems] and #wlink("stm32")[microcontroller] firmware.

#toc()

= C++
- #wlink("volatile")[volatile]
- #wlink("bit-manipulation")[Bit manipulation]
- #wlink("pointers")[Pointers and memory-mapped registers]

= Difference from C

```Cpp
#include <iostream>

int main() {
    std::cout << "Hello World!" << '\n';
    return 0;
}
```

There is the iostream library knows how to display text on the screen. It's like borrowing a megaphone so everyone can hear you!
= See also
- #wlink("stm32")[STM32]
- #wlink("embedded-systems")[Embedded systems]

#note(
  title: "c++",
  date: "2026-11-12",
  zid: 20261112145512,
  tags: (),
  aliases: (),
  description: "",
)