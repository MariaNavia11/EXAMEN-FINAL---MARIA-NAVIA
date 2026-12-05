-------------------------------------------------------------------------------
-- tb_proyecto.vhd  -  Testbench de top_proyecto (ALU + Memoria con BUTTON0)
-- SOLO para simular en ModelSim. NO se agrega al proyecto de Quartus.
--
--  MODO ALU:      FA + 06 = 00 (Z=1, C=1)   y   05 - 05 = 00 (Z=1, C=0)
--  MODO MEMORIA:  ROM 00 = 86, 01 = AA; RAM C8 <- 7A y CD <- C6;
--                 port E0 <- 55 y reset con SW9.
-- El dip-switch entra invertido por el pull-up: DIP = not valor (dipv).
-------------------------------------------------------------------------------
library IEEE;
use IEEE.std_logic_1164.all;

entity tb_proyecto is
end entity tb_proyecto;

architecture tb_arch of tb_proyecto is

  signal CLOCK_50 : std_logic := '0';
  signal BUTTON0  : std_logic := '1';
  signal SW       : std_logic_vector (9 downto 0) := (others => '0');
  signal DIP      : std_logic_vector (7 downto 0) := (others => '1');
  signal LEDG     : std_logic_vector (9 downto 0);
  signal HEX0_D   : std_logic_vector (6 downto 0);
  signal HEX1_D   : std_logic_vector (6 downto 0);
  signal HEX2_D   : std_logic_vector (6 downto 0);
  signal HEX3_D   : std_logic_vector (6 downto 0);
  signal HEX0_DP  : std_logic;
  signal HEX1_DP  : std_logic;
  signal HEX2_DP  : std_logic;
  signal HEX3_DP  : std_logic;
  signal fin      : boolean := false;

  function dipv (v : std_logic_vector (7 downto 0)) return std_logic_vector is
  begin
    return not v;
  end function;

  function swv (s9, w8 : std_logic; addr : std_logic_vector (7 downto 0))
    return std_logic_vector is
  begin
    return s9 & w8 & addr;
  end function;

  function seg7 (n : std_logic_vector (3 downto 0)) return std_logic_vector is
  begin
    case n is
      when "0000" => return "1000000";
      when "0001" => return "1111001";
      when "0010" => return "0100100";
      when "0011" => return "0110000";
      when "0100" => return "0011001";
      when "0101" => return "0010010";
      when "0110" => return "0000010";
      when "0111" => return "1111000";
      when "1000" => return "0000000";
      when "1001" => return "0010000";
      when "1010" => return "0001000";
      when "1011" => return "0000011";
      when "1100" => return "1000110";
      when "1101" => return "0100001";
      when "1110" => return "0000110";
      when "1111" => return "0001110";
      when others => return "1111111";
    end case;
  end function;

  procedure check8 (signal hi, lo : in std_logic_vector (6 downto 0);
                    expected      : in std_logic_vector (7 downto 0);
                    msg           : in string) is
  begin
    if (hi = seg7(expected(7 downto 4))) and (lo = seg7(expected(3 downto 0))) then
      report "OK: " & msg severity note;
    else
      report "FALLO: " & msg severity error;
    end if;
  end procedure;

  procedure check_bit (signal s : in std_logic;
                       expected : in std_logic;
                       msg      : in string) is
  begin
    if s = expected then
      report "OK: " & msg severity note;
    else
      report "FALLO: " & msg severity error;
    end if;
  end procedure;

  procedure check_leds (signal s : in std_logic_vector (7 downto 0);
                        expected : in std_logic_vector (7 downto 0);
                        msg      : in string) is
  begin
    if s = expected then
      report "OK: " & msg severity note;
    else
      report "FALLO: " & msg severity error;
    end if;
  end procedure;

  signal leds_low : std_logic_vector (7 downto 0);

begin

  leds_low <= LEDG(7 downto 0);

  CLK_PROC : process
  begin
    while not fin loop
      CLOCK_50 <= '0'; wait for 10 ns;
      CLOCK_50 <= '1'; wait for 10 ns;
    end loop;
    wait;
  end process;

  DUT : entity work.top_proyecto
    port map (CLOCK_50 => CLOCK_50,
              BUTTON0  => BUTTON0,
              SW       => SW,
              DIP      => DIP,
              LEDG     => LEDG,
              HEX0_D   => HEX0_D,
              HEX1_D   => HEX1_D,
              HEX2_D   => HEX2_D,
              HEX3_D   => HEX3_D,
              HEX0_DP  => HEX0_DP,
              HEX1_DP  => HEX1_DP,
              HEX2_DP  => HEX2_DP,
              HEX3_DP  => HEX3_DP);

  STIM : process
  begin
    wait for 100 ns;

    -------------------------------------------------------------------
    -- MODO ALU (arranca en este modo)
    -------------------------------------------------------------------
    check_bit(LEDG(9), '0', "arranca en modo ALU (LEDG9 apagado)");

    -- FA + 06 (suma: SW9 = 0, SW8 = 0)
    SW  <= swv('0', '0', x"FA");
    DIP <= dipv(x"06");
    wait for 100 ns;
    check8(HEX3_D, HEX2_D, x"00", "FA + 06 = 00");
    check8(HEX1_D, HEX0_D, x"06", "display 1-0 muestra B = 06");
    check_bit(LEDG(2), '1', "bandera Z = 1");
    check_bit(LEDG(0), '1', "bandera C = 1");

    -- 05 - 05 (resta: SW8 = 1)
    SW  <= swv('0', '1', x"05");
    DIP <= dipv(x"05");
    wait for 100 ns;
    check8(HEX3_D, HEX2_D, x"00", "05 - 05 = 00");
    check_bit(LEDG(2), '1', "bandera Z = 1 en la resta");
    check_bit(LEDG(0), '0', "bandera C = 0 en la resta");

    -------------------------------------------------------------------
    -- Cambio a MODO MEMORIA (baja SW8 y presiona BUTTON0)
    -------------------------------------------------------------------
    SW <= swv('0', '0', x"00");
    wait for 60 ns;
    BUTTON0 <= '0';  wait for 100 ns;
    BUTTON0 <= '1';  wait for 100 ns;
    check_bit(LEDG(9), '1', "modo memoria (LEDG9 encendido)");

    -- ROM
    SW <= swv('0', '0', x"00");  wait for 100 ns;
    check8(HEX3_D, HEX2_D, x"86", "ROM 00 = 86");
    check8(HEX1_D, HEX0_D, x"00", "display 1-0 muestra la direccion 00");
    SW <= swv('0', '0', x"01");  wait for 100 ns;
    check8(HEX3_D, HEX2_D, x"AA", "ROM 01 = AA");

    -- RAM: C8 <- 7A
    DIP <= dipv(x"7A");
    SW  <= swv('0', '0', x"C8");  wait for 60 ns;
    SW  <= swv('0', '1', x"C8");  wait for 100 ns;
    SW  <= swv('0', '0', x"C8");  wait for 100 ns;
    check8(HEX3_D, HEX2_D, x"7A", "RAM C8 = 7A");
    check8(HEX1_D, HEX0_D, x"C8", "display 1-0 muestra la direccion C8");

    -- RAM: CD <- C6
    DIP <= dipv(x"C6");
    SW  <= swv('0', '0', x"CD");  wait for 60 ns;
    SW  <= swv('0', '1', x"CD");  wait for 100 ns;
    SW  <= swv('0', '0', x"CD");  wait for 100 ns;
    check8(HEX3_D, HEX2_D, x"C6", "RAM CD = C6");

    -- Port de salida E0 <- 55
    DIP <= dipv(x"55");
    SW  <= swv('0', '0', x"E0");  wait for 60 ns;
    SW  <= swv('0', '1', x"E0");  wait for 100 ns;
    SW  <= swv('0', '0', x"E0");  wait for 100 ns;
    check_leds(leds_low, x"55", "port E0 = 55 en LEDG7..0");

    -- Reset (SW9 arriba) borra el port
    SW <= swv('1', '0', x"E0");  wait for 100 ns;
    check_leds(leds_low, x"00", "reset con SW9 borra el port");
    SW <= swv('0', '0', x"C8");  wait for 100 ns;

    -- Al volver a modo ALU la RAM conserva sus datos
    BUTTON0 <= '0';  wait for 100 ns;
    BUTTON0 <= '1';  wait for 100 ns;
    check_bit(LEDG(9), '0', "vuelve a modo ALU");
    BUTTON0 <= '0';  wait for 100 ns;
    BUTTON0 <= '1';  wait for 100 ns;
    SW <= swv('0', '0', x"C8");  wait for 100 ns;
    check8(HEX3_D, HEX2_D, x"7A", "la RAM conserva 7A en C8");

    report "FIN de la simulacion" severity note;
    fin <= true;
    wait;
  end process;

end architecture tb_arch;
