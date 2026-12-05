# Proyecto microcontrolador: ALU y memoria (ROM, RAM y Port) en la DE0

Tarjeta: Terasic DE0 (Cyclone III EP3C16F484C6). Quartus II 13.1.
Base: LaMeres (2019), seccion 13.3 (pag. 453-463) y diapositivas del curso.

## Carpetas (tres proyectos de Quartus independientes)

| Carpeta | Proyecto | Archivo a abrir |
|---|---|---|
| `1_ALU` | ALU con suma y resta | `ALU.qpf` |
| `2_MEMORIA` | Memoria ROM + RAM + Port | `MEMORIA.qpf` |
| `3_ALU_MEMORIA` | ALU y memoria juntas | `PROYECTO.qpf` |

Los pines ya vienen asignados en el `.qsf` de cada proyecto.
Compilar: Processing > Start Compilation. Programar: Tools > Programmer (USB-Blaster, RUN).

## Dip-switch de 8 posiciones (header J4 / GPIO 0)

Cada interruptor: un lado al pin de J4, resistencia de 10k del mismo pin a 3.3 V (pin 29), otro lado a GND (pin 30 o 12).
NUNCA usar el pin 11 (5 V).

| Interruptor (bit) | 1 (bit 0) | 2 | 3 | 4 | 5 | 6 | 7 | 8 (bit 7) |
|---|---|---|---|---|---|---|---|---|
| Pin de J4 | 2 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |

Lectura: interruptor ON = 1, OFF = 0 (el codigo invierte la entrada por el pull-up).

No se necesita ningun cable extra: solo el dip-switch en J4.

## Proyecto 1: ALU
A = SW0-SW7, B = dip-switch, SW9 abajo y SW8 abajo = suma, SW8 arriba = resta.
Displays 3-2 = resultado, displays 1-0 = B, LEDG3..0 = N Z V C.
- FA + 06 = 00 con LEDG2 (Z) y LEDG0 (C) encendidos.
- 05 - 05 = 00 con Z encendido.

## Proyecto 2: memoria
Direccion = SW0-SW7, dato = dip-switch, SW8 = write, SW9 = reset (arriba = normal, abajo = reset de los ports).
Displays 3-2 = dato leido, displays 1-0 = direccion. ROM 00-7F, RAM 80-DF, port salida E0-EF, port entrada F0-FF.
- ROM en 00 a 05: 86 AA 96 E0 20 00.
- RAM: direccion C8 <- 7A y CD <- C6 (poner dato, subir y bajar SW8), luego leer con SW8 abajo.

## Proyecto 3: ALU + memoria (`PROYECTO.qpf`)
Un solo programa con dos modos. BUTTON0 (H2) cambia de modo cada vez que se presiona.
LEDG9 apagado = modo ALU (arranca asi), LEDG9 encendido = modo memoria.

Modo ALU: A = SW0-SW7, B = dip-switch, SW9 SW8 = 00 suma, 01 resta.
Displays 3-2 = resultado, displays 1-0 = B, LEDG3..0 = N Z V C.

Modo memoria: direccion = SW0-SW7, dato = dip-switch, SW8 = write, SW9 arriba = reset de los ports.
Displays 3-2 = dato leido, displays 1-0 = direccion, LEDG7..0 = port de salida E0, LEDG8 = write.
Los datos de la RAM se conservan al cambiar de modo. Antes de cambiar de modo, baja SW8.

Pruebas: modo ALU FA + 06 = 00 (Z y C encendidos) y 05 - 05 = 00 (Z encendido).
Modo memoria: ROM 00 a 05 = 86 AA 96 E0 20 00; RAM C8 <- 7A y CD <- C6.
