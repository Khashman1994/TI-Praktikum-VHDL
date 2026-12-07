-- Versuch 2e (freiwillig): Ampelsteuerung, Moore-Automat
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ampel is
	generic (
		CNT_OFL : positive := 50000000-1 -- Sekundentakt ofl
	);
	port (
		reset_n    : in  std_logic; -- Key3
		clk        : in  std_logic; -- 50 MHz
		taste      : in  std_logic; -- Key0: Taste an Fussgaengerampel (DE1: gedrueckt = '0')
		ledg7_out  : out std_logic;
		ledg30_out : out std_logic_vector(3 downto 0);
		ledr93_out : out std_logic_vector(9 downto 3);
		ledr0_out  : out std_logic
	);
end entity ampel;

architecture arch of ampel is

	constant KEY_PRESSED : std_logic := '0';

	signal cnt    : unsigned(25 downto 0);
	signal time_s : unsigned(4 downto 0);

	type main_state_t is (wait_for_idle, idle, r_g_r, r_o_r, r_r_r, r_r_g, r_ro_r, reset);
	signal main_state, next_main_state : main_state_t;

	type ampel_colour_t is (rot, gruen, orange, rot_orange);
	signal fa_colour, va_colour : ampel_colour_t;

	signal ledg7  : std_logic;
	signal ledg30 : std_logic_vector(3 downto 0);
	signal ledr93 : std_logic_vector(9 downto 3);
	signal ledr0  : std_logic;

begin

ampel_control : process(clk, reset_n) is
begin
	if (reset_n = '0') then
		main_state      <= reset;
		next_main_state <= reset;
		cnt    <= (others => '0');
		time_s <= (others => '0');
	elsif rising_edge(clk) then
		main_state <= next_main_state; -- z_reg

		if cnt = to_unsigned(CNT_OFL, cnt'length) or main_state = idle then
			cnt <= (others => '0');
		else
			cnt <= cnt + 1;
		end if;

		if main_state = reset then
			time_s <= (others => '0');
		elsif main_state /= idle and cnt = CNT_OFL then
			time_s <= time_s + 1;
		end if;

		case main_state is
		when reset =>                          -- reset timer / rot-orange / rot
			va_colour <= rot_orange;
			fa_colour <= rot;
			next_main_state <= wait_for_idle;

		when wait_for_idle =>                  -- run / gruen / rot
			va_colour <= gruen;
			fa_colour <= rot;
			if time_s = 7 then
				next_main_state <= idle;
			elsif taste = KEY_PRESSED then
				next_main_state <= r_g_r;
			else
				next_main_state <= wait_for_idle;
			end if;

		when idle =>                           -- stop / gruen / rot
			va_colour <= gruen;
			fa_colour <= rot;
			if taste = KEY_PRESSED then
				next_main_state <= r_g_r;
			else
				next_main_state <= idle;
			end if;

		when r_g_r =>                          -- run / gruen / rot, bis 10 s
			va_colour <= gruen;
			fa_colour <= rot;
			if time_s = 10 then
				next_main_state <= r_o_r;
			else
				next_main_state <= r_g_r;
			end if;

		when r_o_r =>                          -- run / orange / rot, bis 12 s
			va_colour <= orange;
			fa_colour <= rot;
			if time_s = 12 then
				next_main_state <= r_r_r;
			else
				next_main_state <= r_o_r;
			end if;

		when r_r_r =>                          -- run / rot / rot, bis 13 s bzw. bis 20 s
			va_colour <= rot;
			fa_colour <= rot;
			if time_s = 13 then
				next_main_state <= r_r_g;
			elsif time_s = 20 then
				next_main_state <= r_ro_r;
			else
				next_main_state <= r_r_r;
			end if;

		when r_r_g =>                          -- run / rot / gruen, bis 18 s
			va_colour <= rot;
			fa_colour <= gruen;
			if time_s = 18 then
				next_main_state <= r_r_r;
			else
				next_main_state <= r_r_g;
			end if;

		when r_ro_r =>                         -- run / rot-orange / rot, bis 21 s
			va_colour <= rot_orange;
			fa_colour <= rot;
			if time_s = 21 then
				next_main_state <= reset;
			else
				next_main_state <= r_ro_r;
			end if;
		end case;

		-- Fussgaengerampel
		if fa_colour = rot then
			ledr0 <= '1'; ledg7 <= '0';
		elsif fa_colour = gruen then
			ledr0 <= '0'; ledg7 <= '1';
		end if;

		-- Verkehrsampel
		if va_colour = rot then
			ledr93 <= "1111110"; ledg30 <= (others => '0');
		elsif va_colour = orange then
			ledr93 <= "1010100"; ledg30 <= (others => '0');
		elsif va_colour = rot_orange then
			ledr93 <= "1110101"; ledg30 <= (others => '0');
		elsif va_colour = gruen then
			ledr93 <= (others => '0'); ledg30 <= (others => '1');
		end if;
	end if;

	ledg7_out  <= ledg7;
	ledg30_out <= ledg30;
	ledr93_out <= ledr93;
	ledr0_out  <= ledr0;
end process ampel_control;

end architecture arch;
