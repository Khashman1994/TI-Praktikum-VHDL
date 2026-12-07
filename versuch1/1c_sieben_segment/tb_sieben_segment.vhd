-- Testbench 1c: vergleicht alle 16 Muster und prueft den "when others"-Zweig
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_sieben_segment is end entity;

architecture sim of tb_sieben_segment is
	type muster_t is array (0 to 15) of std_logic_vector(6 downto 0);
	constant SOLL : muster_t := (
		"1000000", "1111001", "0100100", "0110000", "0011001", "0010010", "0000010", "1111000",
		"0000000", "0010000", "0001000", "0000011", "1000110", "0100001", "0000110", "0001110");
	signal bin     : std_logic_vector(3 downto 0);
	signal led_hex : std_logic_vector(6 downto 0);
begin
	dut : entity work.sieben_segment port map (bin => bin, led_hex => led_hex);

	stim : process
	begin
		for i in 0 to 15 loop
			bin <= std_logic_vector(to_unsigned(i, 4));
			wait for 10 ns;
			assert led_hex = SOLL(i) report "1c: falsches Muster bei " & integer'image(i) severity error;
		end loop;
		bin <= "00X0";
		wait for 10 ns;
		assert led_hex = "0111111" report "1c: when others liefert keinen Strich" severity error;
		report "tb_sieben_segment: PASS";
		wait;
	end process;
end architecture;
