-- Hilfsmodul fuer 2d: BCD/Hex-Ziffer -> 7-Segment-Muster (low-aktiv, g f e d c b a)
library ieee;
use ieee.std_logic_1164.all;

entity hex_to_seven is
	port (
		hex           : in  std_logic_vector(3 downto 0);
		seven_segment : out std_logic_vector(6 downto 0)
	);
end entity hex_to_seven;

architecture verhalten of hex_to_seven is
begin
	with hex select
		seven_segment <= "1000000" when "0000",
		                 "1111001" when "0001",
		                 "0100100" when "0010",
		                 "0110000" when "0011",
		                 "0011001" when "0100",
		                 "0010010" when "0101",
		                 "0000010" when "0110",
		                 "1111000" when "0111",
		                 "0000000" when "1000",
		                 "0010000" when "1001",
		                 "0111111" when others;   -- "-" (kein gueltiger BCD-Wert)
end architecture verhalten;
