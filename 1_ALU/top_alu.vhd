-------------------------------------------------------------------------------
-- top_alu.vhd  -  Proyecto 1: ALU (suma y resta) en la DE0
--   Registro A (8 bits)  = SW0-SW7
--   Registro B (8 bits)  = Dip-switch externo (header GPIO0, J4)
--   ALU_Sel (3 bits)     = '0' & SW9 & SW8
--                          SW9=0: SW8 abajo = suma, SW8 arriba = resta
--   NZVC                 -> LEDG3..LEDG0
--   ALU_Result           -> Display3 y Display2 (hexadecimal)
--   Registro B           -> Display1 y Display0 (hexadecimal)
-------------------------------------------------------------------------------
library IEEE;
use IEEE.std_logic_1164.all;

entity top_alu is
  port ( SW      : in  std_logic_vector (9 downto 0);
         DIP     : in  std_logic_vector (7 downto 0);
         LEDG    : out std_logic_vector (3 downto 0);
         HEX0_D  : out std_logic_vector (6 downto 0);
         HEX1_D  : out std_logic_vector (6 downto 0);
         HEX2_D  : out std_logic_vector (6 downto 0);
         HEX3_D  : out std_logic_vector (6 downto 0);
         HEX0_DP : out std_logic;
         HEX1_DP : out std_logic;
         HEX2_DP : out std_logic;
         HEX3_DP : out std_logic);
end entity top_alu;

architecture top_alu_arch of top_alu is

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

  signal ALU_Sel : std_logic_vector (2 downto 0);
  signal Result  : std_logic_vector (7 downto 0);
  signal NZVC    : std_logic_vector (3 downto 0);
  signal dato_dip : std_logic_vector (7 downto 0);   -- dip-switch corregido: ON = 1

begin
  -- Con las resistencias pull-up, el interruptor en ON entrega '0'.
  -- Se invierte aqui para que  ON = 1  y  OFF = 0.
  dato_dip <= not DIP;


  ALU_Sel <= '0' & SW(9) & SW(8);

  U_ALU : alu port map (A       => SW(7 downto 0),
                        B       => dato_dip,
                        ALU_Sel => ALU_Sel,
                        NZVC    => NZVC,
                        Result  => Result);

  LEDG <= NZVC;   -- LEDG3 = N, LEDG2 = Z, LEDG1 = V, LEDG0 = C

  D3 : decodificador_7seg port map (hex => Result(7 downto 4), seg => HEX3_D);
  D2 : decodificador_7seg port map (hex => Result(3 downto 0), seg => HEX2_D);
  D1 : decodificador_7seg port map (hex => dato_dip(7 downto 4), seg => HEX1_D);
  D0 : decodificador_7seg port map (hex => dato_dip(3 downto 0), seg => HEX0_D);

  HEX0_DP <= '1';
  HEX1_DP <= '1';
  HEX2_DP <= '1';
  HEX3_DP <= '1';

end architecture top_alu_arch;
