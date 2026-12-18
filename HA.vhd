library ieee;
use ieee.std_logic_1164.all;

entity HA is
port
	(
		-- Input ports
		A		: in 	std_logic;
		B		: in 	std_logic;
		-- Output ports
		R		: out std_logic;
		Cout	: out std_logic
	);
end HA;

architecture structural of HA is
begin

R <= A xor B;
Cout <= (A and B);
	
end structural;