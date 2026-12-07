-- Steckboard Versuch 1h: Volladdierer aus zwei Halbaddierern und einem ODER
-- Zi = Xi xor Yi xor Ci,  Ci+1 = Xi*Yi + Ci*(Xi xor Yi)
library ieee;
use ieee.std_logic_1164.all;

entity volladdierer is
	port (
		x, y, c_in : in  std_logic;
		z, c_out   : out std_logic
	);
end entity volladdierer;

architecture struktur of volladdierer is
	signal h, c1, c2 : std_logic;
begin
	ha1 : entity work.halbaddierer port map (x => x, y => y,    z => h, c => c1);
	ha2 : entity work.halbaddierer port map (x => h, y => c_in, z => z, c => c2);
	c_out <= c1 or c2;   -- c1 und c2 sind nie gleichzeitig 1
end architecture struktur;
