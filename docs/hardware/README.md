# Hardware & Peripherals Docs

For board integration, firmware flow, and peripheral architecture.

Gloamy's hardware subsystem enables direct control of microcontrollers and peripherals via the `Peripheral` trait. Each board exposes tools for GPIO, ADC, and sensor operations, allowing agent-driven hardware interaction on boards like STM32 Nucleo, Raspberry Pi, and ESP32. See [design.md](design.md) for the full architecture.

## Entry Points

- Architecture and peripheral model: [design.md](design.md)
- Add a new board/tool: [adding-boards.md](adding-boards.md)
- Nucleo setup: [nucleo.md](nucleo.md)
- Arduino Uno R4 WiFi setup: [arduino-uno-q.md](arduino-uno-q.md)

## Datasheets

- Datasheet index: [../datasheets](../datasheets)
- STM32 Nucleo-F401RE: [../datasheets/nucleo-f401re.md](../datasheets/nucleo-f401re.md)
- Arduino Uno: [../datasheets/arduino-uno.md](../datasheets/arduino-uno.md)
- ESP32: [../datasheets/esp32.md](../datasheets/esp32.md)
