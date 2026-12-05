-------------------------------------------------------------------------------
-- rom_128x8_sync.vhd  -  Memoria de programa (ROM) 128 x 8, lectura sincrona
-- Direcciones 0 a 127 (x"00" a x"7F").
-- Basada en LaMeres 2019, Sec. 13.3.3.1 (pag. 456-457).
-- Contenido (direcciones 0-5): LDA_IMM AA, STA_DIR E0, BRA 00
-- Al leer en la FPGA se debe ver: 86 AA 96 E0 20 00
-------------------------------------------------------------------------------
library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;
use work.instrucciones_pkg.all;

entity rom_128x8_sync is
  port ( address  : in  std_logic_vector (7 downto 0);
         clock    : in  std_logic;
         data_out : out std_logic_vector (7 downto 0));
end entity rom_128x8_sync;

architecture rom_128x8_sync_arch of rom_128x8_sync is

  type rom_type is array (0 to 127) of std_logic_vector(7 downto 0);

  constant ROM : rom_type := (0      => LDA_IMM,
                              1      => x"AA",
                              2      => STA_DIR,
                              3      => x"E0",
                              4      => BRA,
                              5      => x"00",
                              others => x"00");

  signal EN : std_logic;

begin

  enable : process (address)
  begin
    if ((to_integer(unsigned(address)) >= 0) and
        (to_integer(unsigned(address)) <= 127)) then
      EN <= '1';
    else
      EN <= '0';
    end if;
  end process;

  memory : process (clock)
  begin
    if (clock'event and clock = '1') then
      if (EN = '1') then
        data_out <= ROM(to_integer(unsigned(address(6 downto 0))));
      end if;
    end if;
  end process;

end architecture rom_128x8_sync_arch;
