library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity counter is
	generic (
		PRE_OFL : natural := 5_000_000 - 1   -- volle 10-Hz-Periode = 100 ms
	);
	port (
		reset_n            : in  std_logic;                     -- KEY3
		clk                : in  std_logic;                     -- 50 MHz
		switches           : in  std_logic_vector(7 downto 0);  -- SW7..SW0
		cnt_enable         : in  std_logic;                     -- SW9
		ofl_rd             : in  std_logic;                     -- KEY0
		cnt_rd             : in  std_logic;                     -- KEY1
		cnt_val_act        : out std_logic_vector(7 downto 0);  -- rote LEDs
		cnt_val_stored_out : out std_logic_vector(7 downto 0)   -- gruene LEDs
	);
end entity counter;

architecture arch of counter is

	constant KEY_PRESSED : std_logic := '0';   -- DE1: Taster low-aktiv (TI-Board: '1')

	signal pre_cnt    : unsigned(22 downto 0);
	signal tick_10hz  : std_logic;
	signal ofl_val    : unsigned(7 downto 0);
	signal cnt        : unsigned(7 downto 0);
	signal cnt_stored : std_logic_vector(7 downto 0);

begin

	cnt_proc : process(clk, reset_n) is
	begin
		if reset_n = '0' then                 -- asynchroner Reset
			pre_cnt    <= (others => '0');
			tick_10hz  <= '0';
			ofl_val    <= (others => '1');      -- Startwert 255
			cnt        <= (others => '0');
			cnt_stored <= (others => '0');

		elsif rising_edge(clk) then

			-- 1) Vorteiler: Enable-Puls alle 100 ms
			if pre_cnt = PRE_OFL then
				pre_cnt   <= (others => '0');
				tick_10hz <= '1';
			else
				pre_cnt   <= pre_cnt + 1;
				tick_10hz <= '0';
			end if;

			-- 2) Ueberlaufwert synchron uebernehmen (KEY0)
			if ofl_rd = KEY_PRESSED then
				ofl_val <= unsigned(switches);
			end if;

			-- 3) Zaehlwert synchron speichern (KEY1)
			if cnt_rd = KEY_PRESSED then
				cnt_stored <= std_logic_vector(cnt);
			end if;

			-- 4) Zaehler: nur bei SW9 = 1 und nur alle 100 ms
			if cnt_enable = '1' and tick_10hz = '1' then
				if cnt >= ofl_val then
					cnt <= (others => '0');
				else
					cnt <= cnt + 1;
				end if;
			end if;

		end if;
	end process cnt_proc;

	cnt_val_act        <= std_logic_vector(cnt);  -- TI-Board: not std_logic_vector(cnt)
	cnt_val_stored_out <= cnt_stored;              -- TI-Board: not cnt_stored

end architecture arch;
