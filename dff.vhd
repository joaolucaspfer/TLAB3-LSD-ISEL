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

architecture structural of D_FF is
  component D_LATCH is
    port (
      D     : in  std_logic;
      E     : in  std_logic;
      RESET : in  std_logic;
      Q     : out std_logic
    );
  end component;

  signal clk_n, q_master : std_logic;
begin
  clk_n <= not CLK;

  MASTER : D_LATCH
    port map (D => D, E => clk_n, RESET => RESET, Q => q_master);

  SLAVE : D_LATCH
    port map (D => q_master, E => CLK, RESET => RESET, Q => Q);
end structural;
