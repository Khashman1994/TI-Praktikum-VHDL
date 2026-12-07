-- Testbench Steckboard Versuch 1: prueft alle Schaltungen erschoepfend
-- gegen eine Referenz, die direkt aus der Aufgabenstellung folgt.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_steckboard_v1 is end entity;

architecture sim of tb_steckboard_v1 is
	signal x, y, c, en : std_logic := '0';
	signal s : std_logic_vector(3 downto 0);
	signal xor_z, z0, z1, z2, pt, sum, cout : std_logic;

	function b(v : boolean) return std_logic is
	begin
		if v then return '1'; else return '0'; end if;
	end function;
begin
	u_xor : entity work.xor_nand port map (x, y, xor_z);
	u_kmp : entity work.komparator_1bit port map (x, y, en, z0, z1, z2);
	u_pt  : entity work.pseudotetraden port map (s, pt);
	u_va  : entity work.volladdierer port map (x, y, c, sum, cout);

	stim : process
		variable xi, yi, ci, summe : integer;
	begin
		-- 1d, 1e: alle Kombinationen von X, Y und EN
		for i in 0 to 7 loop
			xi := i mod 2; yi := (i / 2) mod 2;
			x  <= b(xi = 1); y <= b(yi = 1); en <= b(i >= 4);
			wait for 10 ns;
			assert xor_z = b(xi /= yi) report "1d: XOR falsch" severity error;
			assert z0 = (en and b(xi < yi))  report "1e: Z0 falsch" severity error;
			assert z1 = (en and b(xi = yi))  report "1e: Z1 falsch" severity error;
			assert z2 = (en and b(xi > yi))  report "1e: Z2 falsch" severity error;
		end loop;

		-- 1f: LED genau bei Werten > 9
		for i in 0 to 15 loop
			s <= std_logic_vector(to_unsigned(i, 4));
			wait for 10 ns;
			assert pt = b(i > 9) report "1f: falsch bei " & integer'image(i) severity error;
		end loop;

		-- 1h: Xi + Yi + Ci = 2*Ci+1 + Zi fuer alle 8 Kombinationen
		for i in 0 to 7 loop
			xi := i mod 2; yi := (i / 2) mod 2; ci := i / 4;
			x <= b(xi = 1); y <= b(yi = 1); c <= b(ci = 1);
			wait for 10 ns;
			summe := xi + yi + ci;
			assert sum = b(summe mod 2 = 1) and cout = b(summe >= 2)
				report "1h: Volladdierer falsch bei " & integer'image(i) severity error;
		end loop;

		report "tb_steckboard_v1: PASS";
		wait;
	end process;
end architecture;
