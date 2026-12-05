-------------------------------------------------------------------------------
-- top_proyecto.vhd - PROYECTO COMPLETO: ALU + MEMORIA EN LA MISMA DE0
--
-- Une las dos practicas (ALU y memoria ROM/RAM/Port) en un solo diseno.
-- Como las dos usan los mismos switches, el mismo dip-switch y los mismos
-- displays, el pulsador BUTTON0 cambia de MODO:
--
--   * Cada vez que presionas BUTTON0 el modo cambia: ALU <-> MEMORIA.
--   * LEDG9 apagado   = MODO ALU
--   * LEDG9 encendido = MODO MEMORIA
--   * Al programar la tarjeta arranca en MODO ALU.
--
-- MODO ALU (igual que top_alu.vhd):
--   Registro A -> SW0-SW7        Registro B -> dip-switch (ON = 1)
--   SW9 SW8 = 0 0 -> SUMA        SW9 SW8 = 0 1 -> RESTA
--   LEDG3..LEDG0 = N Z V C
--   Display 3-2 = ALU_Result     Display 1-0 = Registro B
--
-- MODO MEMORIA (igual que top_memoria.vhd):
--   Address -> SW0-SW7           Data_in -> dip-switch (ON = 1)
--   SW8 = write (arriba escribe) SW9 = reset de los ports (arriba = reset)
--   LEDG7..LEDG0 = port de salida E0       LEDG8 = write
--   Display 3-2 = Data_out       Display 1-0 = Address
--
-- La memoria NO se borra al pasar al modo ALU: en modo ALU la escritura y el
-- reset de la memoria quedan desactivados, asi que al volver al modo memoria
-- los datos de la RAM siguen ahi.
-------------------------------------------------------------------------------
library IEEE;
use IEEE.std_logic_1164.all;

entity top_proyecto is
  port ( CLOCK_50 : in  std_logic;                     -- reloj 50 MHz (G21)
         BUTTON0  : in  std_logic;                     -- cambia de modo (H2)
         SW       : in  std_logic_vector (9 downto 0); -- switches SW0-SW9
         DIP      : in  std_logic_vector (7 downto 0); -- dip-switch externo
         LEDG     : out std_logic_vector (9 downto 0); -- LEDs verdes
         HEX0_D   : out std_logic_vector (6 downto 0);
         HEX1_D   : out std_logic_vector (6 downto 0);
         HEX2_D   : out std_logic_vector (6 downto 0);
         HEX3_D   : out std_logic_vector (6 downto 0);
         HEX0_DP  : out std_logic;
         HEX1_DP  : out std_logic;
         HEX2_DP  : out std_logic;
         HEX3_DP  : out std_logic);
end entity top_proyecto;

architecture top_proyecto_arch of top_proyecto is

  component alu
    port ( A       : in  std_logic_vector (7 downto 0);
           B       : in  std_logic_vector (7 downto 0);
           ALU_Sel : in  std_logic_vector (2 downto 0);
           NZVC    : out std_logic_vector (3 downto 0);
           Result  : out std_logic_vector (7 downto 0));
  end component;

  component decodificador_7seg
    port ( hex : in  std_logic_vector (3 downto 0);
           seg : out std_logic_vector (6 downto 0));
  end component;

  -- Selector de modo: '0' = ALU, '1' = MEMORIA
  signal modo   : std_logic := '0';
  signal b_sync : std_logic := '1';   -- boton sincronizado con el reloj
  signal b_prev : std_logic := '1';   -- valor anterior del boton

  -- Senales de la ALU
  signal ALU_Sel    : std_logic_vector (2 downto 0);
  signal ALU_Result : std_logic_vector (7 downto 0);
  signal NZVC       : std_logic_vector (3 downto 0);

  -- Senales de la memoria
  signal mem_write   : std_logic;
  signal mem_reset_n : std_logic;
  signal data_out    : std_logic_vector (7 downto 0);
  signal port_out_00 : std_logic_vector (7 downto 0);

  -- Dip-switch corregido: ON = 1
  signal dato_dip : std_logic_vector (7 downto 0);

  -- Lo que se muestra en los displays
  signal disp32 : std_logic_vector (7 downto 0);   -- displays 3 y 2
  signal disp10 : std_logic_vector (7 downto 0);   -- displays 1 y 0

begin

  ---------------------------------------------------------------------------
  -- CAMBIO DE MODO CON BUTTON0
  -- El pulsador de la DE0 vale '1' suelto y '0' presionado. Se detecta el
  -- instante en que pasa de '1' a '0' para cambiar de modo UNA vez por
  -- cada pulsacion.
  ---------------------------------------------------------------------------
  CAMBIO_MODO : process (CLOCK_50)
  begin
    if (CLOCK_50'event and CLOCK_50 = '1') then
      b_sync <= BUTTON0;
      b_prev <= b_sync;
      if (b_prev = '1' and b_sync = '0') then
        modo <= not modo;
      end if;
    end if;
  end process CAMBIO_MODO;

  -- Con las resistencias pull-up, el interruptor en ON entrega '0'.
  -- Se invierte para que  ON = 1  y  OFF = 0.
  dato_dip <= not DIP;

  ---------------------------------------------------------------------------
  -- ALU
  ---------------------------------------------------------------------------
  ALU_Sel <= '0' & SW(9) & SW(8);

  U_ALU : alu
    port map ( A       => SW(7 downto 0),
               B       => dato_dip,
               ALU_Sel => ALU_Sel,
               NZVC    => NZVC,
               Result  => ALU_Result);

  ---------------------------------------------------------------------------
  -- MEMORIA (ROM + RAM + Port)
  -- En modo ALU: no se escribe y no hay reset (los datos se conservan).
  -- En modo memoria: SW8 = write y SW9 arriba = reset (activo en '0').
  ---------------------------------------------------------------------------
  mem_write   <= SW(8)     when modo = '1' else '0';
  mem_reset_n <= not SW(9) when modo = '1' else '1';

  U_MEM : entity work.memory
    port map ( address     => SW(7 downto 0),
               data_in     => dato_dip,
               write       => mem_write,
               clock       => CLOCK_50,
               reset       => mem_reset_n,
               data_out    => data_out,
               port_out_00 => port_out_00);

  ---------------------------------------------------------------------------
  -- DISPLAYS segun el modo
  ---------------------------------------------------------------------------
  disp32 <= data_out       when modo = '1' else ALU_Result;
  disp10 <= SW(7 downto 0) when modo = '1' else dato_dip;

  D3 : decodificador_7seg port map (hex => disp32(7 downto 4), seg => HEX3_D);
  D2 : decodificador_7seg port map (hex => disp32(3 downto 0), seg => HEX2_D);
  D1 : decodificador_7seg port map (hex => disp10(7 downto 4), seg => HEX1_D);
  D0 : decodificador_7seg port map (hex => disp10(3 downto 0), seg => HEX0_D);

  HEX0_DP <= '1';
  HEX1_DP <= '1';
  HEX2_DP <= '1';
  HEX3_DP <= '1';

  ---------------------------------------------------------------------------
  -- LEDs segun el modo
  ---------------------------------------------------------------------------
  LEDG(7 downto 0) <= port_out_00 when modo = '1' else "0000" & NZVC;
  LEDG(8)          <= SW(8)       when modo = '1' else '0';
  LEDG(9)          <= modo;

end architecture top_proyecto_arch;
