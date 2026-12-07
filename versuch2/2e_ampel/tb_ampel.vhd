-- Testbench 2e: verkleinerte Zeiten (1 "Sekunde" = 10 Takte = 200 ns)
-- Prueft den Ablauf: Ruhe (VA gruen / FA rot) -> Taste -> orange -> rot ->
-- Fussgaenger gruen -> rot -> rot-orange -> zurueck zu gruen.
-- Taste wie auf dem DE1-Board low-aktiv (gedrueckt = '0').
library ieee;
use ieee.std_logic_1164.all;

entity tb_ampel is end entity;

architecture sim of tb_ampel is
	constant T_CLK : time := 20 ns;
	constant T_SEK : time := 10 * T_CLK;
	signal clk     : std_logic := '0';
	signal done    : boolean := false;
	signal reset_n : std_logic := '0';
	signal taste   : std_logic := '1';
	signal ledg7, ledr0 : std_logic;
	signal ledg30 : std_logic_vector(3 downto 0);
	signal ledr93 : std_logic_vector(9 downto 3);
begin
	clk <= not clk after T_CLK / 2 when not done;

	dut : entity work.ampel generic map (CNT_OFL => 9)
		port map (reset_n, clk, taste, ledg7, ledg30, ledr93, ledr0);

	stim : process
		variable t0 : time;
	begin
		wait for 2 * T_CLK; reset_n <= '1';
		wait for 9 * T_SEK;   -- > 7 s: Ruhezustand idle
		assert ledg30 = "1111" and ledr0 = '1' and ledg7 = '0'
			report "2e: Ruhe - erwartet VA gruen, FA rot" severity error;

		taste <= '0'; wait for 2 * T_CLK; taste <= '1';
		t0 := now;
		-- Der Sekundenzaehler laeuft seit dem Reset (steht in idle bei 7 s). Relativ zum
		-- Tastendruck: orange +3..+5 s, FA gruen +6..+11 s, rot-orange +13..+14 s
		wait for 4 * T_SEK - (now - t0);
		assert ledr93 = "1010100" and ledg30 = "0000" report "2e: erwartet VA orange" severity error;
		wait for 8 * T_SEK - (now - t0);
		assert ledg7 = '1' and ledr0 = '0' and ledr93 = "1111110"
			report "2e: erwartet FA gruen, VA rot" severity error;
		wait for 12 * T_SEK - (now - t0);
		assert ledg7 = '0' and ledr0 = '1' report "2e: erwartet FA wieder rot" severity error;
		wait for 16 * T_SEK - (now - t0);
		assert ledg30 = "1111" and ledr0 = '1' report "2e: erwartet wieder VA gruen" severity error;

		report "tb_ampel: PASS";
		done <= true;
		wait;
	end process;
end architecture;
