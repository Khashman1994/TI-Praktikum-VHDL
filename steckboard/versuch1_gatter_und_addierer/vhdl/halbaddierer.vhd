-- Steckboard Versuch 1g: Halbaddierer aus zwei Gattern
library ieee;
use ieee.std_logic_1164.all;

entity halbaddierer is
	port (
		x, y : in  std_logic;
		z, c : out std_logic   -- Summenbit, Uebertrag
	);
end entity halbaddierer;

architecture gatter of halbaddierer is
begin
	z <= x xor y;   -- Antivalenz (Pos. 23)
	c <= x and y;   -- UND (Pos. 32)
end architecture gatter;
