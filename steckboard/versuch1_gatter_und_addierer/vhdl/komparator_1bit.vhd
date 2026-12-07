-- Steckboard Versuch 1e: 1-Bit-Komparator mit Enable
-- Z0 = EN * /X * Y   (X < Y)
-- Z1 = EN * /(X xor Y)  (X = Y)
-- Z2 = EN * X * /Y   (X > Y)
library ieee;
use ieee.std_logic_1164.all;

entity komparator_1bit is
	port (
		x, y, en   : in  std_logic;
		z0, z1, z2 : out std_logic
	);
end entity komparator_1bit;

architecture gatter of komparator_1bit is
begin
	z0 <= en and (not x) and y;
	z1 <= en and (x xnor y);
	z2 <= en and x and (not y);
end architecture gatter;
