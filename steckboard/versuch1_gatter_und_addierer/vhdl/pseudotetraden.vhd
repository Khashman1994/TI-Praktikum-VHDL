-- Steckboard Versuch 1f: Erkennung der Pseudotetraden (Werte 10..15)
-- DNF mit 6 Mintermen, minimiert: Y = S3*S2 + S3*S1 = S3*(S2 + S1)
library ieee;
use ieee.std_logic_1164.all;

entity pseudotetraden is
	port (
		s : in  std_logic_vector(3 downto 0);   -- S3..S0
		y : out std_logic
	);
end entity pseudotetraden;

architecture gatter of pseudotetraden is
begin
	y <= s(3) and (s(2) or s(1));   -- ein ODER + ein UND, S0 wird nicht gebraucht
end architecture gatter;
