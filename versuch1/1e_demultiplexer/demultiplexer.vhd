-- Versuch 1e: 1:8-Demultiplexer
-- Das Eingangssignal a wird auf den durch s adressierten Ausgang gelegt,
-- alle anderen Ausgaenge bleiben in Ruhe ('1' = LED aus).
library ieee;
use ieee.std_logic_1164.all;

entity demultiplexer is
	port (
		a : in  std_logic;                     -- Schalter SW0
		s : in  std_logic_vector(2 downto 0);  -- Adresse, Taster PB2..PB0
		x : out std_logic_vector(7 downto 0)   -- LEDG7..LEDG0 (low-aktiv)
	);
end entity demultiplexer;

architecture verhalten of demultiplexer is
begin
	x(0) <= not a when s = "000" else '1';
	x(1) <= not a when s = "001" else '1';
	x(2) <= not a when s = "010" else '1';
	x(3) <= not a when s = "011" else '1';
	x(4) <= not a when s = "100" else '1';
	x(5) <= not a when s = "101" else '1';
	x(6) <= not a when s = "110" else '1';
	x(7) <= not a when s = "111" else '1';
end architecture verhalten;
