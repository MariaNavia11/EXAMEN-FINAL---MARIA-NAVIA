-------------------------------------------------------------------------------
-- memory.vhd  -  Sistema de memoria: ROM + RAM + Port (entrada/salida)
-- Basado en LaMeres 2019, Sec. 13.3.3 (pag. 455-459).
--   ROM  : 0   a 127  (00 - 7F)
--   RAM  : 128 a 223  (80 - DF)
--   Port de salida  : E0 - EF (con almacenamiento y reset activo en '0')
--   Port de entrada : F0 - FF (sin almacenamiento)
-------------------------------------------------------------------------------
library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity memory is
  port ( address     : in  std_logic_vector (7 downto 0);
         data_in     : in  std_logic_vector (7 downto 0);
         write       : in  std_logic;
         clock       : in  std_logic;
         reset       : in  std_logic := '1';
         data_out    : out std_logic_vector (7 downto 0);

         port_in_00  : in  std_logic_vector (7 downto 0) := x"00";
         port_in_01  : in  std_logic_vector (7 downto 0) := x"00";
         port_in_02  : in  std_logic_vector (7 downto 0) := x"00";
         port_in_03  : in  std_logic_vector (7 downto 0) := x"00";
         port_in_04  : in  std_logic_vector (7 downto 0) := x"00";
         port_in_05  : in  std_logic_vector (7 downto 0) := x"00";
         port_in_06  : in  std_logic_vector (7 downto 0) := x"00";
         port_in_07  : in  std_logic_vector (7 downto 0) := x"00";
         port_in_08  : in  std_logic_vector (7 downto 0) := x"00";
         port_in_09  : in  std_logic_vector (7 downto 0) := x"00";
         port_in_10  : in  std_logic_vector (7 downto 0) := x"00";
         port_in_11  : in  std_logic_vector (7 downto 0) := x"00";
         port_in_12  : in  std_logic_vector (7 downto 0) := x"00";
         port_in_13  : in  std_logic_vector (7 downto 0) := x"00";
         port_in_14  : in  std_logic_vector (7 downto 0) := x"00";
         port_in_15  : in  std_logic_vector (7 downto 0) := x"00";

         port_out_00 : out std_logic_vector (7 downto 0);
         port_out_01 : out std_logic_vector (7 downto 0);
         port_out_02 : out std_logic_vector (7 downto 0);
         port_out_03 : out std_logic_vector (7 downto 0);
         port_out_04 : out std_logic_vector (7 downto 0);
         port_out_05 : out std_logic_vector (7 downto 0);
         port_out_06 : out std_logic_vector (7 downto 0);
         port_out_07 : out std_logic_vector (7 downto 0);
         port_out_08 : out std_logic_vector (7 downto 0);
         port_out_09 : out std_logic_vector (7 downto 0);
         port_out_10 : out std_logic_vector (7 downto 0);
         port_out_11 : out std_logic_vector (7 downto 0);
         port_out_12 : out std_logic_vector (7 downto 0);
         port_out_13 : out std_logic_vector (7 downto 0);
         port_out_14 : out std_logic_vector (7 downto 0);
         port_out_15 : out std_logic_vector (7 downto 0));
end entity memory;

architecture memory_arch of memory is

  component rom_128x8_sync
    port ( address  : in  std_logic_vector (7 downto 0);
           clock    : in  std_logic;
           data_out : out std_logic_vector (7 downto 0));
  end component;

  component rw_96x8_sync
    port ( address  : in  std_logic_vector (7 downto 0);
           data_in  : in  std_logic_vector (7 downto 0);
           write    : in  std_logic;
           clock    : in  std_logic;
           data_out : out std_logic_vector (7 downto 0));
  end component;

  type port_array is array (0 to 15) of std_logic_vector (7 downto 0);

  signal rom_data_out : std_logic_vector (7 downto 0);
  signal rw_data_out  : std_logic_vector (7 downto 0);
  signal port_in      : port_array;
  signal port_out     : port_array;

begin

  -- ROM (0 a 127) y RAM (128 a 223)
  U1 : rom_128x8_sync port map (address  => address,
                                clock    => clock,
                                data_out => rom_data_out);

  U2 : rw_96x8_sync   port map (address  => address,
                                data_in  => data_in,
                                write    => write,
                                clock    => clock,
                                data_out => rw_data_out);

  -- Puertos de entrada: F0 a FF
  port_in(0)  <= port_in_00;  port_in(1)  <= port_in_01;
  port_in(2)  <= port_in_02;  port_in(3)  <= port_in_03;
  port_in(4)  <= port_in_04;  port_in(5)  <= port_in_05;
  port_in(6)  <= port_in_06;  port_in(7)  <= port_in_07;
  port_in(8)  <= port_in_08;  port_in(9)  <= port_in_09;
  port_in(10) <= port_in_10;  port_in(11) <= port_in_11;
  port_in(12) <= port_in_12;  port_in(13) <= port_in_13;
  port_in(14) <= port_in_14;  port_in(15) <= port_in_15;

  -- Puertos de salida: E0 a EF (equivale a los procesos U3, U4, ... del libro)
  OUT_PORTS : for i in 0 to 15 generate
    U3 : process (clock, reset)
    begin
      if (reset = '0') then
        port_out(i) <= x"00";
      elsif (clock'event and clock = '1') then
        if (address = std_logic_vector(to_unsigned(224 + i, 8)) and write = '1') then
          port_out(i) <= data_in;
        end if;
      end if;
    end process;
  end generate;

  port_out_00 <= port_out(0);   port_out_01 <= port_out(1);
  port_out_02 <= port_out(2);   port_out_03 <= port_out(3);
  port_out_04 <= port_out(4);   port_out_05 <= port_out(5);
  port_out_06 <= port_out(6);   port_out_07 <= port_out(7);
  port_out_08 <= port_out(8);   port_out_09 <= port_out(9);
  port_out_10 <= port_out(10);  port_out_11 <= port_out(11);
  port_out_12 <= port_out(12);  port_out_13 <= port_out(13);
  port_out_14 <= port_out(14);  port_out_15 <= port_out(15);

  -- Multiplexor de data_out segun la direccion
  MUX1 : process (address, rom_data_out, rw_data_out, port_in)
  begin
    if    ((to_integer(unsigned(address)) >= 0) and
           (to_integer(unsigned(address)) <= 127)) then
      data_out <= rom_data_out;

    elsif ((to_integer(unsigned(address)) >= 128) and
           (to_integer(unsigned(address)) <= 223)) then
      data_out <= rw_data_out;

    elsif (to_integer(unsigned(address)) >= 240) then
      data_out <= port_in(to_integer(unsigned(address)) - 240);

    else
      data_out <= x"00";
    end if;
  end process;

end architecture memory_arch;
