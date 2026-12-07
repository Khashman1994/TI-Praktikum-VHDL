-- Testbench 2d: CNT_OFL = 1 -> alle 2 Takte eine Hundertstelsekunde.
-- Nach 1234 Schritten muss die Anzeige 12.34 zeigen, nach Stopp stehen bleiben,
-- nach weiteren Schritten ueber 99.99 auf 00.00 ueberlaufen.
library ieee;
use ieee.std_logic_1164.all;

entity tb_stoppuhr is end entity;

architecture sim of tb_stoppuhr is
	constant T_CLK  : time := 20 ns;
	constant T_STEP : time := 2 * T_CLK;
	type seg_t is array (0 to 9) of std_logic_vector(6 downto 0);
	constant SEG : seg_t := ("1000000", "1111001", "0100100", "0110000", "0011001",
	                         "0010010", "0000010", "1111000", "0000000", "0010000");
	signal clk  : std_logic := '0';
	signal done : boolean := false;
	signal reset_n, start_stop : std_logic := '0';
	signal h0, h1, h2, h3 : std_logic_vector(6 downto 0);
begin
	clk <= not clk after T_CLK / 2 when not done;

	dut : entity work.stoppuhr generic map (CNT_OFL => 1)
		port map (clk, reset_n, start_stop, h0, h1, h2, h3);

	stim : process
	begin
		wait for 2 * T_CLK; reset_n <= '1';
		assert h3 = SEG(0) and h2 = SEG(0) and h1 = SEG(0) and h0 = SEG(0) report "2d: Reset zeigt nicht 00.00" severity error;

		wait until falling_edge(clk);
		start_stop <= '1';
		wait for 1234 * T_STEP;
		start_stop <= '0';
		wait for T_CLK;
		assert h3 = SEG(1) and h2 = SEG(2) and h1 = SEG(3) and h0 = SEG(4)
			report "2d: Anzeige zeigt nicht 12.34" severity error;

		wait for 20 * T_STEP;   -- gestoppt: nichts darf sich aendern
		assert h0 = SEG(4) report "2d: Uhr laeuft trotz Stopp weiter" severity error;

		start_stop <= '1';
		wait for (10000 - 1234) * T_STEP;   -- genau einmal ueber 99.99 hinaus
		start_stop <= '0';
		wait for T_CLK;
		assert h3 = SEG(0) and h2 = SEG(0) and h1 = SEG(0) and h0 = SEG(0)
			report "2d: Ueberlauf 99.99 -> 00.00 falsch" severity error;

		report "tb_stoppuhr: PASS";
		done <= true;
		wait;
	end process;
end architecture;
