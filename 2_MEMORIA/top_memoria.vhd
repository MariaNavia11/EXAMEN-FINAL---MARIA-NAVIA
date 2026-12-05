-------------------------------------------------------------------------------
-- top_memoria.vhd  -  Proyecto 2: Memoria ROM, RAM y Port en la DE0
--   Address (8 bits)  = SW0-SW7
--   Data_in (8 bits)  = Dip-switch externo (header GPIO0, J4); se ve en LEDG7..0
--   write   (1 bit)   = SW8
--   reset   (1 bit)   = SW9  (activo en '0': SW9 arriba = funcionamiento normal)
--   clock             = CLOCK_50 (PIN_G21)
--   Data_out          -> Display3 y Display2 (hexadecimal)
--   Address           -> Display1 y Display0 (hexadecimal)
-- ROM: 0-127 (00-7F)   RAM: 128-223 (80-DF)   Port: E0-EF (salida), F0-FF (entrada)
-------------------------------------------------------------------------------
library IEEE;
use IEEE.std_logic_1164.all;

entity top_memoria is
  port ( CLOCK_50 : in  std_logic;
         SW       : in  std_logic_vector (9 downto 0);
         DIP      : in  std_logic_vector (7 downto 0);
         LEDG     : out std_logic_vector (7 downto 0);
         HEX0_D   : out std_logic_vector (6 downto 0);
         HEX1_D   : out std_logic_vector (6 downto 0);
         HEX2_D   : out std_logic_vector (6 downto 0);
         HEX3_D   : out std_logic_vector (6 downto 0);
         HEX0_DP  : out std_logic;
         HEX1_DP  : out std_logic;
         HEX2_DP  : out std_logic;
         HEX3_DP  : out std_logic);
end entity top_memoria;

architecture top_memoria_arch of top_memoria is

  component decodificador_7seg
    port ( hex : in  std_logic_vector (3 downto 0);
           seg : out std_logic_vector (6 downto 0));
  end component;

  signal data_out : std_logic_vector (7 downto 0);
  signal dato_dip : std_logic_vector (7 downto 0);   -- dip-switch corregido: ON = 1

begin
  -- Con las resistencias pull-up, el interruptor en ON entrega '0'.
  -- Se invierte aqui para que  ON = 1  y  OFF = 0.
  dato_dip <= not DIP;


  -- Los puertos de entrada/salida que no se usan quedan sin conectar
  U_MEM : entity work.memory
    port map (address  => SW(7 downto 0),
              data_in  => dato_dip,
              write    => SW(8),
              clock    => CLOCK_50,
              reset    => SW(9),
              data_out => data_out);

  LEDG <= dato_dip;

  D3 : decodificador_7seg port map (hex => data_out(7 downto 4), seg => HEX3_D);
  D2 : decodificador_7seg port map (hex => data_out(3 downto 0), seg => HEX2_D);
  D1 : decodificador_7seg port map (hex => SW(7 downto 4),       seg => HEX1_D);
  D0 : decodificador_7seg port map (hex => SW(3 downto 0),       seg => HEX0_D);

  HEX0_DP <= '1';
  HEX1_DP <= '1';
  HEX2_DP <= '1';
  HEX3_DP <= '1';

end architecture top_memoria_arch;
