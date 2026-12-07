-- Steckboard Versuch 2f: 4-Bit-Schieberegister (SIPO) aus vier JK-Flip-Flops
-- J = Data, K = /Data an der ersten Stufe; jede Stufe uebernimmt Q und /Q der vorigen.
library ieee;
use ieee.std_logic_1164.all;

entity schieberegister is
	port (
		c     : in  std_logic;
		data  : in  std_logic;
		r_n   : in  std_logic;                     -- alle Stufen loeschen
		q     : out std_logic_vector(3 downto 0)    -- q(3..0) = QD QC QB QA
	);
end entity schieberegister;

architecture struktur of schieberegister is
	signal qi, qni : std_logic_vector(3 downto 0);
	signal data_n  : std_logic;
begin
	data_n <= not data;   -- auf dem Board: Buchse /Q der Eingabetaste

	ff_a : entity work.jk_ff port map (c => c, j => data, k => data_n, r_n => r_n, q => qi(0), q_n => qni(0));
	kette : for i in 1 to 3 generate
		ff : entity work.jk_ff port map (c => c, j => qi(i-1), k => qni(i-1), r_n => r_n, q => qi(i), q_n => qni(i));
	end generate;

	q <= qi;
end architecture struktur;
