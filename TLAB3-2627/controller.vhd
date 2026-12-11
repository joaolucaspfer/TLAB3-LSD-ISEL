library ieee;
use ieee.std_logic_1164.all;

entity controller is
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
end entity;

architecture structural of controller is
  component D_FF is
    port (
      CLK   : in  std_logic;
      RESET : in  std_logic;
      D     : in  std_logic;
      Q     : out std_logic
    );
  end component;

  signal q_load, q_check, q_exec, q_done : std_logic;
  signal d_load, d_check, d_exec, d_done : std_logic;
  signal idle, s_meta, s_sync, s_prev, s : std_logic;
  signal show_reg, show_d : std_logic;
begin
  s <= s_sync and not s_prev;
  idle <= not (q_load or q_check or q_exec or q_done);

  d_load  <= (idle or q_done) and s;
  d_check <= q_load or q_exec;
  d_exec  <= q_check and not zero;
  d_done  <= (q_check and zero) or (q_done and not s);
  show_d  <= show_reg or q_done;

  -- Sincronizador de Start e detetor de flanco.
  META_FF : D_FF port map (CLK => clk, RESET => rst, D => start, Q => s_meta);
  SYNC_FF : D_FF port map (CLK => clk, RESET => rst, D => s_meta, Q => s_sync);
  PREV_FF : D_FF port map (CLK => clk, RESET => rst, D => s_sync, Q => s_prev);

  -- Registos dos estados; IDLE corresponde a todos os bits de estado a zero.
  LOAD_STATE  : D_FF port map (CLK => clk, RESET => rst, D => d_load, Q => q_load);
  CHECK_STATE : D_FF port map (CLK => clk, RESET => rst, D => d_check, Q => q_check);
  EXEC_STATE  : D_FF port map (CLK => clk, RESET => rst, D => d_exec, Q => q_exec);
  DONE_STATE  : D_FF port map (CLK => clk, RESET => rst, D => d_done, Q => q_done);

  SHOW_VALID : D_FF
    port map (CLK => clk, RESET => rst, D => show_d, Q => show_reg);

  load    <= q_load;
  acc     <= q_exec;
  dec     <= q_exec;
  capture <= q_done;
  show    <= show_reg;
end structural;
