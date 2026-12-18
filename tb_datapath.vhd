library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_datapath is
end entity;

architecture sim of tb_datapath is
  signal clk, rst, load, acc, dec, capture, zero : std_logic := '0';
  signal mcand, mplier : std_logic_vector(4 downto 0) := (others => '0');
  signal mult : std_logic_vector(9 downto 0);
  signal sim_done : std_logic := '0';
begin
  uut : entity work.datapath
    port map (
      clk => clk, rst => rst, mcand => mcand, mplier => mplier,
      load => load, acc => acc, dec => dec, capture => capture,
      zero => zero, mult => mult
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

  stimulus : process
    variable previous_mult : std_logic_vector(9 downto 0);

    procedure run_case(a, b : integer) is
    begin
      mcand <= std_logic_vector(to_signed(a, 5));
      mplier <= std_logic_vector(to_signed(b, 5));
      load <= '1';
      wait until rising_edge(clk);
      wait for 1 ns;
      load <= '0';

      assert mult = previous_mult
        report "A saida mudou durante LOAD" severity error;

      for i in 1 to abs(b) loop
        acc <= '1';
        dec <= '1';
        wait until rising_edge(clk);
        wait for 1 ns;
        acc <= '0';
        dec <= '0';

        assert mult = previous_mult
          report "A saida mudou antes de CAPTURE" severity error;
      end loop;

      assert zero = '1'
        report "O contador nao chegou a zero" severity error;

      capture <= '1';
      wait until rising_edge(clk);
      wait for 1 ns;
      capture <= '0';

      assert to_integer(signed(mult)) = a * b
        report "Produto incorreto para " & integer'image(a) & " x " &
               integer'image(b) & ": obtido " &
               integer'image(to_integer(signed(mult)))
        severity error;

      previous_mult := mult;
    end procedure;
  begin
    rst <= '1';
    wait until rising_edge(clk);
    wait until rising_edge(clk);
    wait for 1 ns;
    rst <= '0';
    wait until rising_edge(clk);
    wait for 1 ns;
    previous_mult := mult;

    for a in -16 to 15 loop
      for b in -16 to 15 loop
        run_case(a, b);
      end loop;
    end loop;

    report "Teste exaustivo do datapath concluido." severity note;
    sim_done <= '1';
    wait;
  end process;
end architecture;
