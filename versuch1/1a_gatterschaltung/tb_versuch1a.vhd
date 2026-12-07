-- Testbench 1a: prueft alle 8 Eingangskombinationen gegen die Wahrheitstabelle
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_versuch1a is end entity;

architecture sim of tb_versuch1a is
	signal x : std_logic_vector(2 downto 0);   -- x(2)=X2 ... x(0)=X0
	signal y : std_logic;
	-- Wahrheitstabelle Y fuer X2X1X0 = 000 ... 111 (Minterme 1, 4, 5)
	constant Y_SOLL : std_logic_vector(0 to 7) := "01001100";
begin
	dut : entity work.versuch1a port map (x0 => x(0), x1 => x(1), x2 => x(2), y => y);

	stim : process
	begin
		for i in 0 to 7 loop
			x <= std_logic_vector(to_unsigned(i, 3));
			wait for 10 ns;
			assert y = Y_SOLL(i) report "1a: falscher Wert bei Eingang " & integer'image(i) severity error;
		end loop;
		report "tb_versuch1a: PASS";
		wait;
	end process;
end architecture;
