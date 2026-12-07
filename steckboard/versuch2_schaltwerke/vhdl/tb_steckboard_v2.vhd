-- Testbench Steckboard Versuch 2:
--  * JK-Flip-Flop: alle vier Funktionen und asynchrones Ruecksetzen
--  * Schieberegister: 0001 -> 0010 -> 0100 -> 1000 -> 0000 (mal 2 pro Takt)
--  * Zaehler 2g: alle 16 Uebergaenge (8 Zustaende x G) gegen die Regel
--    "naechste gerade bzw. ungerade Zahl" und das Zykl-Signal
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_steckboard_v2 is end entity;

architecture sim of tb_steckboard_v2 is
	signal c : std_logic := '1';
	-- JK
	signal j, k, r_n_jk, q_jk, qn_jk : std_logic := '1';
	-- Schieberegister
	signal data, r_n_sr : std_logic := '0';
	signal q_sr : std_logic_vector(3 downto 0);
	-- Zaehler
	signal g, r_n_z : std_logic := '0';
	signal q_z : std_logic_vector(2 downto 0);
	signal zykl : std_logic;

	function folge(z : integer; gerade : boolean) return integer is
	begin
		-- naechste gerade bzw. ungerade Zahl modulo 8
		if gerade then
			if z mod 2 = 0 then return (z + 2) mod 8; else return (z + 1) mod 8; end if;
		else
			if z mod 2 = 1 then return (z + 2) mod 8; else return (z + 1) mod 8; end if;
		end if;
	end function;
begin
	u_jk : entity work.jk_ff port map (c => c, j => j, k => k, r_n => r_n_jk, q => q_jk, q_n => qn_jk);
	u_sr : entity work.schieberegister port map (c => c, data => data, r_n => r_n_sr, q => q_sr);
	u_z  : entity work.zaehler_g port map (c => c, g => g, r_n => r_n_z, q => q_z, zykl => zykl);

	stim : process
		procedure takt is   -- Taster T9: druecken und loslassen = eine fallende Flanke
		begin
			c <= '1'; wait for 10 ns; c <= '0'; wait for 10 ns;
		end procedure;
		variable z, soll : integer;
	begin
		------------------------------------------------ JK-Flip-Flop
		r_n_jk <= '0'; wait for 5 ns; r_n_jk <= '1';
		assert q_jk = '0' and qn_jk = '1' report "JK: asynchroner Reset" severity error;
		j <= '1'; k <= '0'; takt; assert q_jk = '1' report "JK: Setzen" severity error;
		j <= '0'; k <= '0'; takt; assert q_jk = '1' report "JK: Speichern" severity error;
		j <= '0'; k <= '1'; takt; assert q_jk = '0' report "JK: Ruecksetzen" severity error;
		j <= '1'; k <= '1'; takt; assert q_jk = '1' report "JK: Toggeln 1" severity error;
		takt;                     assert q_jk = '0' report "JK: Toggeln 2" severity error;
		-- Aenderung nur an der fallenden Flanke
		c <= '1'; wait for 10 ns; assert q_jk = '0' report "JK: reagiert auf steigende Flanke" severity error;
		c <= '0'; wait for 10 ns;

		------------------------------------------------ Schieberegister
		r_n_sr <= '0'; wait for 5 ns; r_n_sr <= '1';
		data <= '1'; takt; data <= '0';
		assert q_sr = "0001" report "2f: erwartet 0001" severity error;
		for i in 1 to 3 loop
			takt;
			assert to_integer(unsigned(q_sr)) = 2**i report "2f: erwartet 2^" & integer'image(i) severity error;
		end loop;
		takt; assert q_sr = "0000" report "2f: Ueberlauf nach 1000 fehlt" severity error;

		------------------------------------------------ Zaehler 2g
		for gv in 0 to 1 loop
			for start in 0 to 7 loop
				-- Startzustand herstellen: Reset auf Z0, dann mit G = 0/1 hinzaehlen
				r_n_z <= '0'; wait for 5 ns; r_n_z <= '1';
				z := 0;
				while z /= start loop
					if start mod 2 = 1 then g <= '0'; z := folge(z, false); else g <= '1'; z := folge(z, true); end if;
					takt;
				end loop;
				assert to_integer(unsigned(q_z)) = start report "2g: Startzustand nicht erreicht" severity error;
				assert zykl = (q_z(2) nor q_z(1)) report "2g: Zykl falsch" severity error;
				-- eigentlicher Uebergang
				if gv = 1 then g <= '1'; else g <= '0'; end if;
				soll := folge(start, gv = 1);
				takt;
				assert to_integer(unsigned(q_z)) = soll
					report "2g: Z" & integer'image(start) & " mit G=" & integer'image(gv) &
					       " -> erwartet Z" & integer'image(soll) & ", ist Z" & integer'image(to_integer(unsigned(q_z)))
					severity error;
			end loop;
		end loop;

		report "tb_steckboard_v2: PASS";
		wait;
	end process;
end architecture;
