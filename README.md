
# BareTTY: Core of Text User Interface on Microcontrollers

This repository contains core components to build Text User Interfaces on microcontrollers:
 * event loop
 * cell buffers
 * canvas
 * rendering planner
 * parser of input ANSI sequences
 * encoder of output ANSI sequences

You can find Widgets Toolkit in [BareTTY: Widgets Toolkit](https://github.com/godunko/baretty_widgets_tookit) repository.

## Design decisions

 * application is executed outside of any interrupt contexts:
   * on `light` runtimes, for example, in Thread Mode of Cortex-M CPU
   * on tasking runtimes, application is executed in own task
 * input/output operations are asynchronous, use of interrupts/DMA is expected
 * each terminal's cell contains one Unicode code point only

## Known incompatible terminal emulators

- `minicom`: although it claims UTF-8 support, it can fail to decode multi-byte UTF-8 sequences when they split across `read()` calls or buffer boundaries.

## License

This project is licensed under the Apache License v2.0 with LLVM Exceptions - see the [LICENSE](LICENSE.txt) file for details.
