-- Testbench 1b: LED (low-aktiv) muss genau fuer die Zahlen 7..15 leuchten
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_versuch1b is end entity;

architecture sim of tb_versuch1b is
	signal s   : std_logic_vector(3 downto 0);
	signal led : std_logic;
begin
	dut : entity work.versuch1b port map (s0 => s(0), s1 => s(1), s2 => s(2), s3 => s(3), led => led);

	stim : process
	begin
		for i in 0 to 15 loop
			s <= std_logic_vector(to_unsigned(i, 4));
			wait for 10 ns;
			if i >= 7 then
				assert led = '0' report "1b: LED muesste bei " & integer'image(i) & " leuchten" severity error;
			else
				assert led = '1' report "1b: LED muesste bei " & integer'image(i) & " aus sein" severity error;
			end if;
		end loop;
		report "tb_versuch1b: PASS";
		wait;
	end process;
end architecture;
