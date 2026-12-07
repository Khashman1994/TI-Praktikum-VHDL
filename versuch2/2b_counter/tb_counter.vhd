-- Testbench 2b: verkleinerter Vorteiler (PRE_OFL = 9 -> Enable-Puls alle 10 Takte)
-- Prueft: Ueberlaufwert speichern, Zaehlzyklus 0..3, Zaehlwert speichern,
-- Schalteraenderung ohne Tastendruck wirkt nicht, Stopp mit SW9, Reset.
-- Taster wie auf dem DE1-Board low-aktiv (gedrueckt = '0').
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_counter is end entity;

architecture sim of tb_counter is
	constant T_CLK  : time := 20 ns;
	constant T_TICK : time := 10 * T_CLK;
	signal clk         : std_logic := '0';
	signal done        : boolean := false;
	signal reset_n     : std_logic := '0';
	signal switches    : std_logic_vector(7 downto 0) := x"03";
	signal cnt_enable  : std_logic := '0';
	signal ofl_rd      : std_logic := '1';
	signal cnt_rd      : std_logic := '1';
	signal act, stored : std_logic_vector(7 downto 0);

	function val(v : std_logic_vector) return integer is
	begin
		return to_integer(unsigned(v));
	end function;
begin
	clk <= not clk after T_CLK / 2 when not done;

	dut : entity work.counter
		generic map (PRE_OFL => 9)
		port map (reset_n, clk, switches, cnt_enable, ofl_rd, cnt_rd, act, stored);

	stim : process
	begin
		wait for 3 * T_CLK;
		reset_n <= '1';
		assert val(act) = 0 and val(stored) = 0 report "2b: Reset setzt nicht auf 0" severity error;

		-- Ueberlaufwert 3 mit KEY0 uebernehmen, danach Schalter verstellen
		ofl_rd <= '0'; wait for 2 * T_CLK; ofl_rd <= '1';
		switches <= x"FF";

		-- zaehlen: nach 10 Pulsen muss der Zaehler bei 2 stehen (0,1,2,3,0,1,2,3,0,1,2)
		wait until falling_edge(clk);
		cnt_enable <= '1';
		wait for 10 * T_TICK + T_CLK;
		assert val(act) = 2 report "2b: erwartet 2, ist " & integer'image(val(act)) severity error;

		-- aktuellen Wert mit KEY1 speichern
		cnt_rd <= '0'; wait for 2 * T_CLK; cnt_rd <= '1';
		assert val(stored) = val(act) report "2b: Speichern mit KEY1 funktioniert nicht" severity error;

		-- Stopp: Wert bleibt stehen
		cnt_enable <= '0';
		wait for T_CLK;
		wait for 5 * T_TICK;
		assert val(act) = 2 report "2b: Zaehler laeuft trotz SW9 = 0 weiter" severity error;

		-- asynchroner Reset
		reset_n <= '0'; wait for 1 ns;
		assert val(act) = 0 and val(stored) = 0 report "2b: asynchroner Reset wirkt nicht" severity error;

		report "tb_counter: PASS";
		done <= true;
		wait;
	end process;
end architecture;
