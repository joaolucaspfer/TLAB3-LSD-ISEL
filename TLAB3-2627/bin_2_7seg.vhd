library IEEE;
use IEEE.std_logic_1164.all;

entity bin_2_7seg is
port(		bin 	: in std_logic_vector(9 downto 0);		
			show : in std_logic;
			HEX0	: out std_logic_vector(7 downto 0);
			HEX1 	: out std_logic_vector(7 downto 0);
			HEX2 	: out std_logic_vector(7 downto 0);
			HEX3 	: out std_logic_vector(7 downto 0)
);		
end bin_2_7seg;

architecture structural of bin_2_7seg is
component int7seg
port(		d		: in STD_LOGIC_vector(3 downto 0);
			dOut	: out std_logic_vector(7 downto 0)
);
end component;

component bin2dec is
generic(	n 			: natural := 9;
			ndigits 	: natural := 3);
port(		bin  	: in  std_logic_vector(n-1 downto 0);
			dec  	: out std_logic_vector(3*4-1 downto 0)  
);
end component;

component adder_nbit is
generic(n : natural := 10);
port(
			a		: in 	std_logic_vector(n-1 downto 0);
			b		: in 	std_logic_vector(n-1 downto 0);
			cin	: in 	std_logic;
			r		: out std_logic_vector(n-1 downto 0);
			cout	: out std_logic;
			ov		: out std_logic	
);
end component;

signal zeros			: std_logic_vector(9 downto 0);
signal sign_ctrl  	: std_logic_vector(9 downto 0);
signal complement1	: std_logic_vector(9 downto 0);

signal mod_value 		: std_logic_vector(9 downto 0);

signal dec				: std_logic_vector(3*4-1 downto 0);

signal HEX0t			: std_logic_vector(7 downto 0);
signal HEX1t			: std_logic_vector(7 downto 0);
signal HEX2t			: std_logic_vector(7 downto 0);
signal HEX3t			: std_logic_vector(7 downto 0);

begin

zeros <= (others => '0');
sign_ctrl <= ( others => bin(9));
complement1 <= bin xor sign_ctrl; 

U1:	adder_nbit 	generic map (10)	port map (a => complement1, b => zeros, cin => bin(9), r=> mod_value, cout => open, ov => open);

U2: 	bin2dec		generic map (10,3) port map (bin => mod_value, dec => dec);

U3: 	int7seg 		port map ( d => dec(3 downto 0), 	dout => HEX0t);
U4: 	int7seg 		port map ( d => dec(7 downto 4), 	dout => HEX1t);
U5: 	int7seg 		port map ( d => dec(11 downto 8), 	dout => HEX2t);

HEX3t <= "10111111" when bin(9) = '1' else "11111111";

HEX0 <= HEX0t when show = '1' else "11111111";
HEX1 <= HEX1t when show = '1' else "11111111";
HEX2 <= HEX2t when show = '1' else "11111111";
HEX3 <= HEX3t when show = '1' else "11111111";
							
end structural;	