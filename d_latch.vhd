library ieee;
use ieee.std_logic_1164.all;

entity D_LATCH is
  port (
    D      : in  std_logic;
    E      : in  std_logic;
    RESET  : in  std_logic;
    Q      : out std_logic
  );
end D_LATCH;

architecture structural of D_LATCH is
  component SR_LATCH is
    port (
      S  : in  std_logic;
      R  : in  std_logic;
      Q  : out std_logic;
      QN : out std_logic
    );
  end component;

  signal set_latch, reset_latch : std_logic;
begin
  set_latch   <= D and E and not RESET;
  reset_latch <= ((not D) and E) or RESET;

  U0 : SR_LATCH
    port map (
      S => set_latch, R => reset_latch, Q => Q, QN => open
    );
end structural;
