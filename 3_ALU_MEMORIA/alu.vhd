-------------------------------------------------------------------------------
-- alu.vhd
-- Unidad Aritmetica Logica de 8 bits: SUMA y RESTA con banderas NZVC.
-- Basada en LaMeres 2019, Sec. 13.3.4.2 "ALU Implementation in VHDL" (pag. 463)
--
--   ALU_Sel = "000" -> SUMA   (Result = A + B)
--   ALU_Sel = "001" -> RESTA  (Result = A - B)
--   otros           -> Result = x"00", NZVC = "0000"
--
--   NZVC(3) = N : negativo (bit 7 del resultado)
--   NZVC(2) = Z : cero     (resultado = x"00")
--   NZVC(1) = V : desbordamiento en complemento a 2
--   NZVC(0) = C : acarreo (suma) / prestamo "borrow" (resta, 1 si A < B)
--
-- Ejemplos del tablero:  250 + 6 = 256 -> Result = 00h, C = 1, Z = 1
--                         5 - 5  = 0   -> Result = 00h, Z = 1
-------------------------------------------------------------------------------
library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity alu is
  port ( A       : in  std_logic_vector (7 downto 0);
         B       : in  std_logic_vector (7 downto 0);
         ALU_Sel : in  std_logic_vector (2 downto 0);
         NZVC    : out std_logic_vector (3 downto 0);
         Result  : out std_logic_vector (7 downto 0));
end entity alu;

architecture alu_arch of alu is
begin

  ALU_PROCESS : process (A, B, ALU_Sel)

    variable Sum_uns : unsigned(8 downto 0);
    variable Sub_uns : unsigned(8 downto 0);

  begin
    if (ALU_Sel = "000") then -- SUMA ----------------------------------------

      --- Sum Calculation ---------------------------------------------------
      Sum_uns := unsigned('0' & A) + unsigned('0' & B);
      Result  <= std_logic_vector(Sum_uns(7 downto 0));

      --- Negative Flag (N) -------------------------------------------------
      NZVC(3) <= Sum_uns(7);

      --- Zero Flag (Z) -----------------------------------------------------
      if (Sum_uns(7 downto 0) = x"00") then
        NZVC(2) <= '1';
      else
        NZVC(2) <= '0';
      end if;

      --- Overflow Flag (V) : POS+POS=NEG o NEG+NEG=POS ----------------------
      if ((A(7)='0' and B(7)='0' and Sum_uns(7)='1') or
          (A(7)='1' and B(7)='1' and Sum_uns(7)='0')) then
        NZVC(1) <= '1';
      else
        NZVC(1) <= '0';
      end if;

      --- Carry Flag (C) ----------------------------------------------------
      NZVC(0) <= Sum_uns(8);

    elsif (ALU_Sel = "001") then -- RESTA ------------------------------------

      --- Sub Calculation ---------------------------------------------------
      Sub_uns := unsigned('0' & A) - unsigned('0' & B);
      Result  <= std_logic_vector(Sub_uns(7 downto 0));

      --- Negative Flag (N) -------------------------------------------------
      NZVC(3) <= Sub_uns(7);

      --- Zero Flag (Z) -----------------------------------------------------
      if (Sub_uns(7 downto 0) = x"00") then
        NZVC(2) <= '1';
      else
        NZVC(2) <= '0';
      end if;

      --- Overflow Flag (V) : POS-NEG=NEG o NEG-POS=POS ----------------------
      if ((A(7)='0' and B(7)='1' and Sub_uns(7)='1') or
          (A(7)='1' and B(7)='0' and Sub_uns(7)='0')) then
        NZVC(1) <= '1';
      else
        NZVC(1) <= '0';
      end if;

      --- Carry/Borrow Flag (C) : 1 cuando A < B (sin signo) ----------------
      NZVC(0) <= Sub_uns(8);

    else -- operacion no usada en esta practica -------------------------------
      Result <= x"00";
      NZVC   <= "0000";
    end if;
  end process;

end architecture alu_arch;
