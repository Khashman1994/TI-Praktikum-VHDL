library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity taktteiler is
	generic (
		CNT_OFL : natural := 2_500_000 - 1   -- halbe 10-Hz-Periode = 50 ms
	);
	port (
		clk      : in  std_logic;  -- 50 MHz
		clk_10Hz : out std_logic   -- an GPIO, fuer das Oszilloskop
	);
end entity taktteiler;

architecture arch of taktteiler is

	signal cnt     : unsigned(21 downto 0) := (others => '0');  -- 22 Bit
	signal clk_int : std_logic := '0';                          -- interne Kopie des Ausgangs

begin

	teiler : process(clk) is
	begin
		if rising_edge(clk) then
			if cnt = CNT_OFL then          -- Ueberlauf erreicht
				cnt     <= (others => '0');
				clk_int <= not clk_int;     -- Flanke des 10-Hz-Taktes wechseln
			else
				cnt <= cnt + 1;
			end if;
		end if;
	end process teiler;

	clk_10Hz <= clk_int;

end architecture arch;
