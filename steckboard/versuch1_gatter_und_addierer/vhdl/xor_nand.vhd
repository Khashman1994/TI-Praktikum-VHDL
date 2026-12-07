-- Steckboard Versuch 1d: XOR nur aus NAND-Gattern (Gatterebene, wie gesteckt)
-- X xor Y = NAND( NAND(/X, Y), NAND(X, /Y) )
library ieee;
use ieee.std_logic_1164.all;

entity xor_nand is
	port (
		x, y : in  std_logic;
		z    : out std_logic
	);
end entity xor_nand;

architecture gatter of xor_nand is
	signal n1, n2, n3, n4 : std_logic;
begin
	n1 <= x nand x;     -- N1: Inverter (auf dem Board: NAND mit einem beschalteten Eingang)
	n2 <= y nand y;     -- N2: Inverter
	n3 <= n1 nand y;    -- N3 = NAND(/X, Y)
	n4 <= x nand n2;    -- N4 = NAND(X, /Y)
	z  <= n3 nand n4;   -- N5
end architecture gatter;
