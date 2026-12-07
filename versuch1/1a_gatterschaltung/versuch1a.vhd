-- Versuch 1a: Gatterschaltung als VHDL-Modell
-- Minimierte Gleichung (KV-Diagramm): Y = /X1 * (X2 + X0)
library ieee;
use ieee.std_logic_1164.all;

entity versuch1a is
	port (
		x0, x1, x2 : in  std_logic;
		y          : out std_logic
	);
end entity versuch1a;

architecture verhalten of versuch1a is
begin
	-- nebenlaeufige Zuweisung: reine Kombinatorik, kein Prozess noetig
	y <= (x2 and not x1) or (not x1 and x0);
end architecture verhalten;
