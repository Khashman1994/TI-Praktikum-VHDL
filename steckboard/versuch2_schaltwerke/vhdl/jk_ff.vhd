-- JK-Flip-Flop wie auf dem Digi-Board: schaltet bei der fallenden Taktflanke,
-- S und R sind asynchron und low-aktiv.
library ieee;
use ieee.std_logic_1164.all;

entity jk_ff is
	port (
		c        : in  std_logic;            -- Takt C1, fallende Flanke
		j, k     : in  std_logic;
		s_n, r_n : in  std_logic := '1';     -- asynchrones Setzen/Ruecksetzen (offen = inaktiv)
		q, q_n   : out std_logic
	);
end entity jk_ff;

architecture verhalten of jk_ff is
	signal q_int : std_logic := '0';
begin
	process(c, s_n, r_n) is
	begin
		if r_n = '0' then
			q_int <= '0';
		elsif s_n = '0' then
			q_int <= '1';
		elsif falling_edge(c) then
			-- charakteristische Gleichung: Q+ = J*/Q + /K*Q
			q_int <= (j and not q_int) or (not k and q_int);
		end if;
	end process;
	q   <= q_int;
	q_n <= not q_int;
end architecture verhalten;
