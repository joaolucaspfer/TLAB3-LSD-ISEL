library ieee;
use ieee.std_logic_1164.all;

entity adder_nbit is
GENERIC(n : natural := 10);
port
	(
		-- Input ports
		A		: in 	std_logic_vector(n-1 downto 0);
		B		: in 	std_logic_vector(n-1 downto 0);
		Cin	: in 	std_logic;
		-- Output ports
		R		: out std_logic_vector(n-1 downto 0);
		Cout	: out std_logic;
		Ov		: out std_logic
	);
end adder_nbit;

architecture structural of adder_nbit is
component FA is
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
end component;
signal Cout_vector : std_logic_vector(n downto 0);
begin
Cout_vector(0) <= Cin;
Cout <= Cout_vector(n);
Ov <= Cout_vector(n) xor Cout_vector(n-1);

circuit_gen : for ii in 0 to n-1 generate
	fa_bit : FA port map (A => A(ii), B => B(ii), Cin => Cout_vector(ii) , R => R(ii), Cout => Cout_vector(ii+1)); 
end generate circuit_gen;


end structural;