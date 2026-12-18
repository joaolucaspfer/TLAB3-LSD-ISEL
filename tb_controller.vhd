library ieee;
use ieee.std_logic_1164.all;

entity tb_controller is
end entity;

architecture sim of tb_controller is
  signal clk, rst, start, zero : std_logic := '0';
  signal load, acc, dec, capture, show : std_logic;
  signal sim_done : std_logic := '0';
begin
  uut : entity work.controller
    port map (
      clk => clk, rst => rst, start => start, zero => zero,
      load => load, acc => acc, dec => dec, capture => capture, show => show
    );

  clock_process : process
  begin
    while sim_done = '0' loop
      wait for 5 ns;
      if sim_done = '0' then
        clk <= not clk;
      end if;
    end loop;
    wait;
  end process;

  process
    procedure tick is
    begin
      wait until rising_edge(clk);
      wait for 1 ns;
    end procedure;

    procedure start_pulse is
    begin
      start <= '1';
      for i in 1 to 3 loop
        tick;
      end loop;
      start <= '0';
    end procedure;
  begin
    rst <= '1';
    tick;
    tick;
    rst <= '0';
    tick;

    assert show = '1' and load = '0' and acc = '0' and dec = '0' and capture = '0'
      report "Sinais incorretos no estado IDLE" severity error;

    zero <= '1';
    start_pulse;
    assert load = '1' and show = '0'
      report "O controlador nao entrou em LOAD ou nao ocultou os displays"
      severity error;

    tick;
    assert load = '0' and acc = '0' and dec = '0' and show = '0'
      report "Sinais incorretos no estado CHECK" severity error;

    assert capture = '1'
      report "O resultado nao foi capturado ao terminar a ultima iteracao"
      severity error;

    tick;
    assert capture = '0' and load = '0' and acc = '0' and dec = '0' and show = '1'
      report "O controlador nao terminou quando zero estava ativo"
      severity error;

    zero <= '0';
    start_pulse;
    assert load = '1' and show = '0'
      report "O controlador nao iniciou o segundo calculo" severity error;

    tick;
    tick;
    assert acc = '1' and dec = '1' and capture = '0'
      report "O controlador nao ativou acumulacao e decremento"
      severity error;

    tick;
    assert acc = '0' and dec = '0' and capture = '0'
      report "O controlador nao regressou a CHECK apos uma iteracao"
      severity error;

    tick;
    assert acc = '1' and dec = '1'
      report "O controlador nao repetiu a iteracao" severity error;

    tick;
    zero <= '1';
    wait for 1 ns;
    assert capture = '1'
      report "O resultado da segunda operacao nao foi sinalizado para captura"
      severity error;
    tick;
    assert capture = '0' and show = '1' and acc = '0' and dec = '0'
      report "O controlador nao terminou apos zero ficar ativo"
      severity error;

    report "Teste do controlador concluido." severity note;
    sim_done <= '1';
    wait;
  end process;
end architecture;
