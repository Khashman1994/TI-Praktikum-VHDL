-- Versuch 1b: Komparator "Zahl >= 7"
-- f = S3 + S2*S1*S0  (Absorption: S3 + /S3*S2*S1*S0 = S3 + S2*S1*S0)
library ieee;
use ieee.std_logic_1164.all;

entity versuch1b is
	port (
		s0, s1, s2, s3 : in  std_logic;   -- Schalter SW0..SW3
		led            : out std_logic    -- gruene LED 0 (low-aktiv)
	);
end entity versuch1b;

architecture verhalten of versuch1b is
	signal f : std_logic;                 -- out-Port ist nicht lesbar -> internes Signal
begin
	f   <= s3 or (s2 and s1 and s0);
	led <= not f;                         -- LED leuchtet bei '0'
end architecture verhalten;
