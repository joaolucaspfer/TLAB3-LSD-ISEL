library ieee;
use ieee.std_logic_1164.all;

entity datapath is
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
end entity;

architecture structural of datapath is
  component adder_nbit is
    generic (n : natural := 10);
    port (
      A    : in  std_logic_vector(n-1 downto 0);
      B    : in  std_logic_vector(n-1 downto 0);
      Cin  : in  std_logic;
      R    : out std_logic_vector(n-1 downto 0);
      Cout : out std_logic;
      Ov   : out std_logic
    );
  end component;

  component D_FF is
    port (
      CLK   : in  std_logic;
      RESET : in  std_logic;
      D     : in  std_logic;
      Q     : out std_logic
    );
  end component;

  signal mreg, mreg_d, mcand_ext : std_logic_vector(9 downto 0);
  signal cnt, cnt_d, mplier_abs, cnt_minus1 : std_logic_vector(4 downto 0);
  signal neg, neg_d : std_logic;
  signal p, p_d, p_sum : std_logic_vector(9 downto 0);
  signal out_reg, out_d : std_logic_vector(9 downto 0);
  signal abs_mask, abs_input : std_logic_vector(4 downto 0);
  signal term_mask, term : std_logic_vector(9 downto 0);
  signal load_mask10, hold_mask10 : std_logic_vector(9 downto 0);
  signal cnt_load_mask, cnt_dec_mask, cnt_hold_mask : std_logic_vector(4 downto 0);
  signal p_acc_mask, p_hold_mask, capture_mask, out_hold_mask : std_logic_vector(9 downto 0);
  signal cnt_dec_en, cnt_hold_en, p_acc_en, p_hold_en : std_logic;
begin
  -- Magnitude de m: m XOR sinal, com carry-in igual ao bit de sinal.
  abs_mask  <= (others => mplier(4));
  abs_input <= mplier xor abs_mask;

  ABSOLUTE_VALUE : adder_nbit
    generic map (n => 5)
    port map (
      A => abs_input, B => "00000", Cin => mplier(4),
      R => mplier_abs, Cout => open, Ov => open
    );

  mcand_ext <= mcand(4) & mcand(4) & mcand(4) & mcand(4) & mcand(4) & mcand;

  -- Seleciona M ou -M para o somador do acumulador.
  term_mask <= (others => neg);
  term      <= mreg xor term_mask;

  ACCUMULATOR_ADDER : adder_nbit
    generic map (n => 10)
    port map (
      A => p, B => term, Cin => neg,
      R => p_sum, Cout => open, Ov => open
    );

  -- cnt - 1 e cnt + 11111 em complemento para 2.
  DECREMENTER : adder_nbit
    generic map (n => 5)
    port map (
      A => cnt, B => "11111", Cin => '0',
      R => cnt_minus1, Cout => open, Ov => open
    );

  load_mask10 <= (others => load);
  hold_mask10 <= (others => not load);
  mreg_d <= (mcand_ext and load_mask10) or (mreg and hold_mask10);

  neg_d <= (mplier(4) and load) or (neg and not load);

  cnt_dec_en  <= dec and not load;
  cnt_hold_en <= not (load or dec);
  cnt_load_mask <= (others => load);
  cnt_dec_mask  <= (others => cnt_dec_en);
  cnt_hold_mask <= (others => cnt_hold_en);
  cnt_d <= (mplier_abs and cnt_load_mask) or
           (cnt_minus1 and cnt_dec_mask) or
           (cnt and cnt_hold_mask);

  p_acc_en  <= acc and not load;
  p_hold_en <= not (load or acc);
  p_acc_mask  <= (others => p_acc_en);
  p_hold_mask <= (others => p_hold_en);
  p_d <= (p_sum and p_acc_mask) or (p and p_hold_mask);

  capture_mask <= (others => capture);
  out_hold_mask <= (others => not capture);
  out_d <= (p and capture_mask) or (out_reg and out_hold_mask);

  -- Multiplicando e sinal do multiplicador.
  MREG0 : D_FF port map (CLK => clk, RESET => rst, D => mreg_d(0), Q => mreg(0));
  MREG1 : D_FF port map (CLK => clk, RESET => rst, D => mreg_d(1), Q => mreg(1));
  MREG2 : D_FF port map (CLK => clk, RESET => rst, D => mreg_d(2), Q => mreg(2));
  MREG3 : D_FF port map (CLK => clk, RESET => rst, D => mreg_d(3), Q => mreg(3));
  MREG4 : D_FF port map (CLK => clk, RESET => rst, D => mreg_d(4), Q => mreg(4));
  MREG5 : D_FF port map (CLK => clk, RESET => rst, D => mreg_d(5), Q => mreg(5));
  MREG6 : D_FF port map (CLK => clk, RESET => rst, D => mreg_d(6), Q => mreg(6));
  MREG7 : D_FF port map (CLK => clk, RESET => rst, D => mreg_d(7), Q => mreg(7));
  MREG8 : D_FF port map (CLK => clk, RESET => rst, D => mreg_d(8), Q => mreg(8));
  MREG9 : D_FF port map (CLK => clk, RESET => rst, D => mreg_d(9), Q => mreg(9));
  NEGREG : D_FF port map (CLK => clk, RESET => rst, D => neg_d, Q => neg);

  -- Contador de iteracoes.
  CNT0 : D_FF port map (CLK => clk, RESET => rst, D => cnt_d(0), Q => cnt(0));
  CNT1 : D_FF port map (CLK => clk, RESET => rst, D => cnt_d(1), Q => cnt(1));
  CNT2 : D_FF port map (CLK => clk, RESET => rst, D => cnt_d(2), Q => cnt(2));
  CNT3 : D_FF port map (CLK => clk, RESET => rst, D => cnt_d(3), Q => cnt(3));
  CNT4 : D_FF port map (CLK => clk, RESET => rst, D => cnt_d(4), Q => cnt(4));

  -- Acumulador e registo do resultado.
  P0 : D_FF port map (CLK => clk, RESET => rst, D => p_d(0), Q => p(0));
  P1 : D_FF port map (CLK => clk, RESET => rst, D => p_d(1), Q => p(1));
  P2 : D_FF port map (CLK => clk, RESET => rst, D => p_d(2), Q => p(2));
  P3 : D_FF port map (CLK => clk, RESET => rst, D => p_d(3), Q => p(3));
  P4 : D_FF port map (CLK => clk, RESET => rst, D => p_d(4), Q => p(4));
  P5 : D_FF port map (CLK => clk, RESET => rst, D => p_d(5), Q => p(5));
  P6 : D_FF port map (CLK => clk, RESET => rst, D => p_d(6), Q => p(6));
  P7 : D_FF port map (CLK => clk, RESET => rst, D => p_d(7), Q => p(7));
  P8 : D_FF port map (CLK => clk, RESET => rst, D => p_d(8), Q => p(8));
  P9 : D_FF port map (CLK => clk, RESET => rst, D => p_d(9), Q => p(9));

  OUT0 : D_FF port map (CLK => clk, RESET => rst, D => out_d(0), Q => out_reg(0));
  OUT1 : D_FF port map (CLK => clk, RESET => rst, D => out_d(1), Q => out_reg(1));
  OUT2 : D_FF port map (CLK => clk, RESET => rst, D => out_d(2), Q => out_reg(2));
  OUT3 : D_FF port map (CLK => clk, RESET => rst, D => out_d(3), Q => out_reg(3));
  OUT4 : D_FF port map (CLK => clk, RESET => rst, D => out_d(4), Q => out_reg(4));
  OUT5 : D_FF port map (CLK => clk, RESET => rst, D => out_d(5), Q => out_reg(5));
  OUT6 : D_FF port map (CLK => clk, RESET => rst, D => out_d(6), Q => out_reg(6));
  OUT7 : D_FF port map (CLK => clk, RESET => rst, D => out_d(7), Q => out_reg(7));
  OUT8 : D_FF port map (CLK => clk, RESET => rst, D => out_d(8), Q => out_reg(8));
  OUT9 : D_FF port map (CLK => clk, RESET => rst, D => out_d(9), Q => out_reg(9));

  zero <= not (cnt(0) or cnt(1) or cnt(2) or cnt(3) or cnt(4));
  mult <= out_reg;
end structural;
