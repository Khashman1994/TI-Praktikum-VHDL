-- Versuch 1d: 8:1-Multiplexer
-- Die Adresse S waehlt eines der 8 Datenbits A aus und legt es auf X.
library ieee;
use ieee.std_logic_1164.all;

entity multiplexer is
	port (
		A : in  std_logic_vector(7 downto 0);  -- Schalter SW7..SW0
		S : in  std_logic_vector(2 downto 0);  -- Adresse, Taster PB2..PB0 (high-aktiv)
		X : out std_logic                      -- LEDR0 (low-aktiv)
	);
end entity multiplexer;

architecture verhalten of multiplexer is
begin
	with S select
		X <= not A(0) when "000",
		     not A(1) when "001",
		     not A(2) when "010",
		     not A(3) when "011",
		     not A(4) when "100",
		     not A(5) when "101",
		     not A(6) when "110",
		     not A(7) when "111",
		     '1'      when others;   -- LED aus
end architecture verhalten;
