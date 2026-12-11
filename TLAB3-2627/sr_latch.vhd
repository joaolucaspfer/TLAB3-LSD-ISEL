library ieee;
use ieee.std_logic_1164.all;

entity SR_LATCH is
  port (
    S  : in  std_logic;
    R  : in  std_logic;
    Q  : out std_logic;
    QN : out std_logic
  );
end SR_LATCH;

architecture structural of SR_LATCH is
  signal q_int, qn_int : std_logic;
begin
  q_int  <= not (R or qn_int);
  qn_int <= not (S or q_int);

  Q  <= q_int;
  QN <= qn_int;
end structural;
