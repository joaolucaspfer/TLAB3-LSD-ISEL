library ieee;
use ieee.std_logic_1164.all;

entity mult_top is
  port (
    MAX10_CLK1_50 : in  std_logic;
    SW   : in  std_logic_vector(9 downto 0);
    KEY  : in  std_logic_vector(1 downto 0);
    LEDR : out std_logic_vector(9 downto 0);
    HEX0 : out std_logic_vector(7 downto 0);
    HEX1 : out std_logic_vector(7 downto 0);
    HEX2 : out std_logic_vector(7 downto 0);
    HEX3 : out std_logic_vector(7 downto 0)
  );
end entity;

architecture structural of mult_top is
  component mult_core is
    port (
      clk    : in  std_logic;
      rst    : in  std_logic;
      start  : in  std_logic;
      mcand  : in  std_logic_vector(4 downto 0);
      mplier : in  std_logic_vector(4 downto 0);
      show   : out std_logic;
      mult   : out std_logic_vector(9 downto 0)
    );
  end component;

  component bin_2_7seg is
    port (
      bin  : in  std_logic_vector(9 downto 0);
      show : in  std_logic;
      HEX0 : out std_logic_vector(7 downto 0);
      HEX1 : out std_logic_vector(7 downto 0);
      HEX2 : out std_logic_vector(7 downto 0);
      HEX3 : out std_logic_vector(7 downto 0)
    );
  end component;

  signal rst, start, show : std_logic;
  signal mult : std_logic_vector(9 downto 0);
begin
  start <= not KEY(0);
  rst   <= not KEY(1);

  U0 : mult_core
    port map (
      clk => MAX10_CLK1_50, rst => rst, start => start,
      mcand => SW(4 downto 0), mplier => SW(9 downto 5),
      show => show, mult => mult
    );

  LEDR <= mult;

  U1 : bin_2_7seg
    port map (
      bin => mult, show => show,
      HEX0 => HEX0, HEX1 => HEX1, HEX2 => HEX2, HEX3 => HEX3
    );
end architecture;
