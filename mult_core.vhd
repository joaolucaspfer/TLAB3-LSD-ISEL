library ieee;
use ieee.std_logic_1164.all;

entity mult_core is
  port (
    clk    : in  std_logic;
    rst    : in  std_logic;
    start  : in  std_logic;
    mcand  : in  std_logic_vector(4 downto 0);
    mplier : in  std_logic_vector(4 downto 0);
    show   : out std_logic;
    mult   : out std_logic_vector(9 downto 0)
  );
end entity;

architecture structural of mult_core is
  component controller is
    port (
      clk     : in  std_logic;
      rst     : in  std_logic;
      start   : in  std_logic;
      zero    : in  std_logic;
      load    : out std_logic;
      acc     : out std_logic;
      dec     : out std_logic;
      capture : out std_logic;
      show    : out std_logic
    );
  end component;

  component datapath is
    port (
      clk     : in  std_logic;
      rst     : in  std_logic;
      mcand   : in  std_logic_vector(4 downto 0);
      mplier  : in  std_logic_vector(4 downto 0);
      load    : in  std_logic;
      acc     : in  std_logic;
      dec     : in  std_logic;
      capture : in  std_logic;
      zero    : out std_logic;
      mult    : out std_logic_vector(9 downto 0)
    );
  end component;

  signal load, acc, dec, capture, show_i, zero : std_logic;
begin
  U0 : controller
    port map (
      clk => clk, rst => rst, start => start, zero => zero,
      load => load, acc => acc, dec => dec, capture => capture, show => show_i
    );

  U1 : datapath
    port map (
      clk => clk, rst => rst, mcand => mcand, mplier => mplier,
      load => load, acc => acc, dec => dec, capture => capture,
      zero => zero, mult => mult
    );

  show <= show_i;
end architecture;
