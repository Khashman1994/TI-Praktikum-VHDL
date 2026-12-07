-- Testbench 1e: nur der adressierte Ausgang darf a (invertiert) fuehren
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_demultiplexer is end entity;

architecture sim of tb_demultiplexer is
	signal a : std_logic;
	signal s : std_logic_vector(2 downto 0);
	signal x : std_logic_vector(7 downto 0);
begin
	dut : entity work.demultiplexer port map (a => a, s => s, x => x);

	stim : process
		variable soll : std_logic_vector(7 downto 0);
	begin
		for wert in 0 to 1 loop
			if wert = 1 then a <= '1'; else a <= '0'; end if;
			for i in 0 to 7 loop
				s <= std_logic_vector(to_unsigned(i, 3));
				wait for 10 ns;
				soll := (others => '1');
				if wert = 1 then soll(i) := '0'; end if;
				assert x = soll report "1e: falsche Ausgaenge bei Adresse " & integer'image(i) severity error;
			end loop;
		end loop;
		report "tb_demultiplexer: PASS";
		wait;
	end process;
end architecture;
