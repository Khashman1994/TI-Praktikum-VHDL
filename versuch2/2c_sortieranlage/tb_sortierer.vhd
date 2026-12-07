-- Testbench 2c: verkleinerte Zeiten (1 "Sekunde" = 10 Takte = 200 ns, Tmax = 6 s)
-- Fall 1 Kunststoff: Motor an, Weiche K, nach Tmax Motor aus.
-- Fall 2 Metall: Weiche auf M und bleibt dort, auch wenn der Sensor wieder 0 ist.
library ieee;
use ieee.std_logic_1164.all;

entity tb_sortierer is end entity;

architecture sim of tb_sortierer is
	constant T_CLK : time := 20 ns;
	constant T_SEK : time := 10 * T_CLK;
	signal clk      : std_logic := '0';
	signal done     : boolean := false;
	signal reset_n  : std_logic := '0';
	signal opt_sens, ind_sens : std_logic := '0';
	signal oe_n, weiche, motor_pwr, motor_dir : std_logic;
begin
	clk <= not clk after T_CLK / 2 when not done;

	dut : entity work.sortierer
		generic map (CNT_OFL => 9, TIME_WEG_MAX => 6)
		port map (reset_n, clk, '1', opt_sens, ind_sens, oe_n, weiche, motor_pwr, motor_dir);

	stim : process
	begin
		wait for 3 * T_CLK; reset_n <= '1'; wait for 3 * T_CLK;
		assert motor_pwr = '0' and weiche = '0' report "2c: nach Reset nicht im Ruhezustand" severity error;
		assert oe_n = '0' report "2c: Pegelwandler nicht freigegeben" severity error;

		-- Fall 1: Kunststoff
		opt_sens <= '1'; wait for 2 * T_CLK; opt_sens <= '0';
		wait for 2 * T_SEK;
		assert motor_pwr = '1' and weiche = '0' and motor_dir = '0'
			report "2c: Kunststoff - Band muesste mit Weiche K laufen" severity error;
		wait for 5 * T_SEK;
		assert motor_pwr = '0' report "2c: Band stoppt nicht nach Tmax" severity error;

		-- Fall 2: Metall
		wait for 2 * T_SEK;
		opt_sens <= '1'; wait for 2 * T_CLK; opt_sens <= '0';
		wait for 2 * T_SEK;
		ind_sens <= '1'; wait for 2 * T_CLK; ind_sens <= '0';
		wait for 1 * T_SEK;
		assert motor_pwr = '1' and weiche = '1'
			report "2c: Metall - Weiche muesste auf M stehen (Sensor ist schon wieder 0)" severity error;
		wait for 5 * T_SEK;
		assert motor_pwr = '0' and weiche = '0' report "2c: nach Tmax nicht zurueck in Z0" severity error;

		report "tb_sortierer: PASS";
		done <= true;
		wait;
	end process;
end architecture;
