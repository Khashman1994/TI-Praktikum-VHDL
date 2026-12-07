-- Steckboard Versuch 2g: synchroner Moore-Automat mit drei JK-Flip-Flops
-- G = 1: naechste gerade Zahl (0,2,4,6,0,...), G = 0: naechste ungerade (1,3,5,7,1,...)
-- Aus den KV-Diagrammen:
--   JA = /G          KA = G
--   JB = KB = G + QA
--   JC = KC = QB * (G + QA)
--   Zykl = /(QC + QB)   (Zyklusanfang: Z0 bzw. Z1)
library ieee;
use ieee.std_logic_1164.all;

entity zaehler_g is
	port (
		c    : in  std_logic;                     -- Takt, fallende Flanke
		g    : in  std_logic;
		r_n  : in  std_logic;                     -- Start in Z0
		q    : out std_logic_vector(2 downto 0);  -- QC QB QA
		zykl : out std_logic
	);
end entity zaehler_g;

architecture struktur of zaehler_g is
	signal qa, qb, qc  : std_logic;
	signal g_n, g_or_qa, jk_c : std_logic;
begin
	g_n     <= not g;            -- Inverter (auf dem Board: Buchse /Q der Taste)
	g_or_qa <= g or qa;          -- ODER
	jk_c    <= qb and g_or_qa;   -- UND

	ff_a : entity work.jk_ff port map (c => c, j => g_n,     k => g,       r_n => r_n, q => qa);
	ff_b : entity work.jk_ff port map (c => c, j => g_or_qa, k => g_or_qa, r_n => r_n, q => qb);
	ff_c : entity work.jk_ff port map (c => c, j => jk_c,    k => jk_c,    r_n => r_n, q => qc);

	q    <= qc & qb & qa;
	zykl <= qc nor qb;           -- NOR
end architecture struktur;
