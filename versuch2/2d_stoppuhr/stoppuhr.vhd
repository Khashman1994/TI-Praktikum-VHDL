-- Versuch 2d (freiwillig): Stoppuhr ss.hh auf vier 7-Segment-Anzeigen
-- Vier kaskadierte BCD-Zaehler (Hundertstel, Zehntel, Sekunden, Zehner-Sekunden),
-- weitergeschaltet von einem Enable-Puls alle 10 ms. Maximal 99,99 s.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity stoppuhr is
	generic (
		CNT_OFL : natural := 500_000 - 1     -- 10 ms bei 50 MHz -> 19-Bit-Zaehler
	);
	port (
		clk        : in  std_logic;                     -- 50 MHz
		reset_n    : in  std_logic;                     -- KEY0, asynchron, low-aktiv
		start_stop : in  std_logic;                     -- SW0: 1 = laeuft
		hex0_out   : out std_logic_vector(6 downto 0);  -- Hundertstel
		hex1_out   : out std_logic_vector(6 downto 0);  -- Zehntel
		hex2_out   : out std_logic_vector(6 downto 0);  -- Einer-Sekunden
		hex3_out   : out std_logic_vector(6 downto 0)   -- Zehner-Sekunden
	);
end entity stoppuhr;

architecture arch of stoppuhr is

	constant ZERO4 : unsigned(3 downto 0) := "0000";

	signal cnt : unsigned(18 downto 0);
	signal hs, zs, s1, s10 : unsigned(3 downto 0);   -- BCD-Stellen

begin

	zaehler : process(clk, reset_n) is
	begin
		if reset_n = '0' then
			cnt <= (others => '0');
			hs  <= ZERO4; zs <= ZERO4; s1 <= ZERO4; s10 <= ZERO4;
		elsif rising_edge(clk) then
			if start_stop = '1' then
				if cnt = CNT_OFL then
					cnt <= (others => '0');
					-- Uebertrag wie beim Kilometerzaehler
					if hs = 9 then
						hs <= ZERO4;
						if zs = 9 then
							zs <= ZERO4;
							if s1 = 9 then
								s1 <= ZERO4;
								if s10 = 9 then
									s10 <= ZERO4;
								else
									s10 <= s10 + 1;
								end if;
							else
								s1 <= s1 + 1;
							end if;
						else
							zs <= zs + 1;
						end if;
					else
						hs <= hs + 1;
					end if;
				else
					cnt <= cnt + 1;
				end if;
			end if;
		end if;
	end process zaehler;

	u_hex0 : entity work.hex_to_seven port map (hex => std_logic_vector(hs),  seven_segment => hex0_out);
	u_hex1 : entity work.hex_to_seven port map (hex => std_logic_vector(zs),  seven_segment => hex1_out);
	u_hex2 : entity work.hex_to_seven port map (hex => std_logic_vector(s1),  seven_segment => hex2_out);
	u_hex3 : entity work.hex_to_seven port map (hex => std_logic_vector(s10), seven_segment => hex3_out);

end architecture arch;
