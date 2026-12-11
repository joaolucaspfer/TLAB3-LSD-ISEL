library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity bin2dec is
	generic(	n			: natural := 8;
				ndigits 	: natural := 3
	);
	port(		bin  		: in  std_logic_vector(n-1 downto 0);
				dec  		: out std_logic_vector(ndigits*4-1 downto 0)  
	);
end entity;

architecture rtl of bin2dec is
begin
    process(bin)
        variable shift_reg : std_logic_vector(ndigits*4 + n - 1 downto 0);
        variable i         : integer;
    begin
        -- Initialize shift register
        shift_reg := (others => '0');
        shift_reg(n-1 downto 0) := bin;

        -- Double Dabble algorithm
        for i in 0 to n-1 loop
            -- Check each BCD digit
            for d in 0 to ndigits-1 loop
                if unsigned(shift_reg(d*4 + n  + 3 downto d*4 + n )) >= 5 then
                    shift_reg(d*4 + n  + 3 downto d*4 + n) := std_logic_vector(unsigned(shift_reg(d*4 + n + 3 downto d*4 + n)) + 3);
                end if;
            end loop;
            -- Shift left
            shift_reg := shift_reg(shift_reg'left-1 downto 0) & '0';
        end loop;

        -- Assign BCD result
        dec <= shift_reg(ndigits*4 + n - 1 downto n);
    end process;
end rtl;
