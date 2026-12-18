library ieee;
use ieee.std_logic_1164.all;

entity FA is
port
	(
		-- Input ports
		A		: in 	std_logic;
		B		: in 	std_logic;
		Cin	: in 	std_logic;
		-- Output ports
		R		: out std_logic;
		Cout	: out std_logic
	);
end FA;

architecture structural of FA is
component HA is
port
	(
		-- Input ports
		A		: in 	std_logic;
		B		: in 	std_logic;
		-- Output ports
		R		: out std_logic;
		Cout	: out std_logic
	);
end component;
signal cAB, cF, rAB : std_logic;
begin

--R <= A xor B xor Cin;
--Cout <= (A and B) or (A and Cin) or (B and Cin);
	
U1 : HA port map (A => A, B => B, R => rAB, Cout => cAB);
U2 : HA port map (A => rAB, B => Cin, R => R, Cout => cF);

Cout <= cAB or cF;
	
end structural;