-- Testbench 1d: fuer jede Adresse muss X das invertierte, gewaehlte Bit sein
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_multiplexer is end entity;

architecture sim of tb_multiplexer is
	signal A : std_logic_vector(7 downto 0) := "00100001";
	signal S : std_logic_vector(2 downto 0);
	signal X : std_logic;
begin
	dut : entity work.multiplexer port map (A => A, S => S, X => X);

	stim : process
	begin
		for muster in 0 to 1 loop
			if muster = 1 then A <= "11011110"; end if;
			for i in 0 to 7 loop
				S <= std_logic_vector(to_unsigned(i, 3));
				wait for 10 ns;
				assert X = not A(i) report "1d: falsches Bit bei Adresse " & integer'image(i) severity error;
			end loop;
		end loop;
		report "tb_multiplexer: PASS";
		wait;
	end process;
end architecture;
