-------------------------------------------------------------------------------
-- decodificador_7seg.vhd
-- Decodificador hexadecimal (0..F) a display de 7 segmentos.
-- Los displays de la DE0 son de ANODO COMUN: el segmento enciende con '0'.
--   seg(0)=a  seg(1)=b  seg(2)=c  seg(3)=d  seg(4)=e  seg(5)=f  seg(6)=g
-------------------------------------------------------------------------------
library IEEE;
use IEEE.std_logic_1164.all;

entity decodificador_7seg is
  port ( hex : in  std_logic_vector (3 downto 0);
         seg : out std_logic_vector (6 downto 0));
end entity decodificador_7seg;

architecture deco_arch of decodificador_7seg is
begin

  DECO : process (hex)
  begin
    case hex is              --  gfedcba
      when "0000" => seg <= "1000000";  -- 0
      when "0001" => seg <= "1111001";  -- 1
      when "0010" => seg <= "0100100";  -- 2
      when "0011" => seg <= "0110000";  -- 3
      when "0100" => seg <= "0011001";  -- 4
      when "0101" => seg <= "0010010";  -- 5
      when "0110" => seg <= "0000010";  -- 6
      when "0111" => seg <= "1111000";  -- 7
      when "1000" => seg <= "0000000";  -- 8
      when "1001" => seg <= "0010000";  -- 9
      when "1010" => seg <= "0001000";  -- A
      when "1011" => seg <= "0000011";  -- b
      when "1100" => seg <= "1000110";  -- C
      when "1101" => seg <= "0100001";  -- d
      when "1110" => seg <= "0000110";  -- E
      when "1111" => seg <= "0001110";  -- F
      when others => seg <= "1111111";  -- apagado
    end case;
  end process;

end architecture deco_arch;
