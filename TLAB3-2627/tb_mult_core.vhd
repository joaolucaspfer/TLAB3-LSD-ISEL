-- Testbench auto-verificavel: testa TODAS as 1024 combinacoes de M e m
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_mult_core is
end entity;

architecture sim of tb_mult_core is
  constant T : time := 10 ns;
  signal clk, rst, start, show : std_logic := '0';
  signal sim_done : std_logic := '0';
  signal mcand, mplier : std_logic_vector(4 downto 0) := (others => '0');
  signal mult : std_logic_vector(9 downto 0);
begin
  uut : entity work.mult_core
    port map (clk => clk, rst => rst, start => start,
              mcand => mcand, mplier => mplier, show => show, mult => mult);

  clock_process : process
  begin
    while sim_done = '0' loop
      wait for T/2;
      if sim_done = '0' then
        clk <= not clk;
      end if;
    end loop;
    wait;
  end process;

  process
    variable errors    : integer := 0;
    variable old_mult  : std_logic_vector(9 downto 0);
    variable old_show  : std_logic;
  begin
    rst <= '1'; wait for 2*T; rst <= '0'; wait for T;

    for a in -16 to 15 loop
      for b in -16 to 15 loop
        old_mult := mult;
        old_show := show;
        mcand  <= std_logic_vector(to_signed(a, 5));
        mplier <= std_logic_vector(to_signed(b, 5));
        start  <= '1';
        for i in 1 to 3 loop wait until rising_edge(clk); end loop;
        wait for 1 ns;
        start <= '0';

        if mult /= old_mult or show /= old_show then
          errors := errors + 1;
          report "ERRO: a saida alterou-se antes do fim do calculo"
            severity error;
        end if;

        if b <= -9 or b >= 9 then
          for i in 1 to 10 loop wait until rising_edge(clk); end loop;
          wait for 1 ns;
          if mult /= old_mult or show /= old_show then
            errors := errors + 1;
            report "ERRO: a saida nao se manteve durante o calculo"
              severity error;
          end if;
        end if;

        for i in 1 to 50 loop wait until rising_edge(clk); end loop;
        wait for 1 ns;

        if show /= '1' or to_integer(signed(mult)) /= a * b then
          errors := errors + 1;
          report "ERRO: " & integer'image(a) & " x " & integer'image(b) &
                 " = " & integer'image(to_integer(signed(mult))) &
                 " (esperado " & integer'image(a * b) & ")" severity error;
        end if;
        wait for 2*T;
      end loop;
    end loop;

    mcand <= std_logic_vector(to_signed(2, 5));
    mplier <= std_logic_vector(to_signed(3, 5));
    start <= '1';
    for i in 1 to 50 loop wait until rising_edge(clk); end loop;
    wait for 1 ns;

    mcand <= std_logic_vector(to_signed(-16, 5));
    mplier <= std_logic_vector(to_signed(-16, 5));
    for i in 1 to 50 loop wait until rising_edge(clk); end loop;
    wait for 1 ns;

    if show /= '1' or to_integer(signed(mult)) /= 6 then
      errors := errors + 1;
      report "ERRO: Start mantido ativo iniciou um calculo adicional"
        severity error;
    end if;

    report "Fim da simulacao. Erros: " & integer'image(errors);
    sim_done <= '1';
    wait;
  end process;
end architecture;
