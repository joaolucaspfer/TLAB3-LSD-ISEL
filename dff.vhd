library ieee;
use ieee.std_logic_1164.all;

entity D_FF is
  port (
    CLK   : in  std_logic;
    RESET : in  std_logic;
    D     : in  std_logic;
    Q     : out std_logic
  );
end D_FF;

architecture edge_assignment of D_FF is
begin
  Q <= '0' when RESET = '1' else
       D when rising_edge(CLK);
end edge_assignment;
