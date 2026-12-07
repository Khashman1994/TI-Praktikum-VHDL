-- Testbench 2a: Mit verkleinertem Ueberlaufwert (CNT_OFL = 4) muss der Ausgang
-- alle 5 Takte umschalten -> Periode = 10 Takte = 200 ns, Tastverhaeltnis 50 %.
-- Im Board (CNT_OFL = 2.499.999) ergibt dasselbe Prinzip 100 ms = 10 Hz.
library ieee;
use ieee.std_logic_1164.all;

entity tb_taktteiler is end entity;

architecture sim of tb_taktteiler is
	constant T_CLK : time := 20 ns;              -- 50 MHz
	signal clk      : std_logic := '0';
	signal clk_10Hz : std_logic;
	signal done     : boolean := false;
begin
	clk <= not clk after T_CLK / 2 when not done;

	dut : entity work.taktteiler generic map (CNT_OFL => 4) port map (clk => clk, clk_10Hz => clk_10Hz);

	check : process
		variable t_rise, t_fall, t_rise2 : time;
	begin
		wait until rising_edge(clk_10Hz); t_rise  := now;
		wait until falling_edge(clk_10Hz); t_fall  := now;
		wait until rising_edge(clk_10Hz); t_rise2 := now;
		assert t_rise2 - t_rise = 10 * T_CLK report "2a: Periode falsch: " & time'image(t_rise2 - t_rise) severity error;
		assert t_fall - t_rise = 5 * T_CLK report "2a: High-Zeit falsch" severity error;
		report "tb_taktteiler: PASS (Periode " & time'image(t_rise2 - t_rise) & ")";
		done <= true;
		wait;
	end process;
end architecture;
