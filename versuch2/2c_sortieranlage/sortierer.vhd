library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity sortierer is
	generic (
		CNT_OFL      : positive := 50_000_000 - 1; -- Sekundentakt overflow
		TIME_WEG_MAX : positive := 6;              -- s, im Praktikum ausprobieren!
		FWD   : std_logic := '0';
		BCK   : std_logic := '1';
		RUN   : std_logic := '1';
		STP   : std_logic := '0';
		WEG_K : std_logic := '0';
		WEG_M : std_logic := '1'
	);
	port (
		reset_n       : in  std_logic; -- KEY3
		clk           : in  std_logic; -- 50 MHz
		oe_in         : in  std_logic; -- SW9
		opt_sens      : in  std_logic; -- optischer Sensor
		ind_sens      : in  std_logic; -- induktiver Sensor
		oe_n_out      : out std_logic;
		weiche_out    : out std_logic;
		motor_pwr_out : out std_logic;
		motor_dir_out : out std_logic
	);
end entity sortierer;

architecture arch of sortierer is

	signal cnt       : unsigned(25 downto 0);
	signal time_s    : unsigned(4 downto 0);
	signal weiche    : std_logic;
	signal motor_pwr : std_logic;
	signal motor_dir : std_logic;

	type main_state_t is (idle, band_kunststoff, band_metall);
	signal main_state, next_main_state : main_state_t;

begin

	sort_control : process(clk, reset_n) is
	begin
		if (reset_n = '0') then
			main_state      <= idle;
			next_main_state <= idle;
			cnt             <= (others => '0');
			time_s          <= (others => '0');
			weiche          <= WEG_K;
			motor_pwr       <= STP;
			motor_dir       <= FWD;

		elsif rising_edge(clk) then
			main_state <= next_main_state; -- z_reg

			-- fast counter, overflow = 1s
			if cnt = to_unsigned(CNT_OFL, cnt'length) or main_state = idle then
				cnt <= (others => '0');
			else
				cnt <= cnt + 1;
			end if;

			-- Sekunden timer
			if main_state = idle then -- reset timer
				time_s <= (others => '0');
			elsif cnt = CNT_OFL then
				time_s <= time_s + 1;
			end if;

			case main_state is

				when idle =>               -- Z0: warte auf opt_sens = '1'
					motor_pwr <= STP;
					motor_dir <= FWD;
					weiche    <= WEG_K;
					if opt_sens = '1' then
						next_main_state <= band_kunststoff;
					else
						next_main_state <= idle;
					end if;

				when band_kunststoff =>    -- Z1: Band laeuft, Weiche K
					motor_pwr <= RUN;
					motor_dir <= FWD;
					weiche    <= WEG_K;
					if time_s >= TIME_WEG_MAX then
						next_main_state <= idle;
					elsif ind_sens = '1' then
						next_main_state <= band_metall;
					else
						next_main_state <= band_kunststoff;
					end if;

				when band_metall =>        -- Z2: Band laeuft, Weiche M
					motor_pwr <= RUN;
					motor_dir <= FWD;
					weiche    <= WEG_M;
					if time_s >= TIME_WEG_MAX then
						next_main_state <= idle;
					else
						next_main_state <= band_metall;
					end if;

			end case;
		end if;

		oe_n_out      <= not oe_in; -- voltage translator active
		weiche_out    <= weiche;
		motor_pwr_out <= motor_pwr;
		motor_dir_out <= motor_dir;

	end process sort_control;

end architecture arch;
