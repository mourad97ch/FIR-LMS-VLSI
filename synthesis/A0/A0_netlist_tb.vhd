library ieee;
use ieee.std_logic_1164.all;
use std.textio.all;
use std.env.all;

entity a0_netlist_tb is
  generic (STARTUP_NS : natural := 200);
end entity;

architecture test of a0_netlist_tb is
  signal clk : std_logic := '0';
  signal x : std_logic_vector(15 downto 0) := (others => '0');
  signal y : std_logic_vector(35 downto 0);
begin
  clk <= not clk after 12.5 ns;

  dut : entity work.A0_corrected
    port map (clk => clk, gateway_in_fix16_14 => x, gateway_out => y);

  stimulus : process
    file inputs : text open read_mode is "input.hex";
    file expected : text open read_mode is "expected.hex";
    file results : text open write_mode is "A0_netlist_results.csv";
    variable input_row, expected_row, row : line;
    variable input_word : std_logic_vector(15 downto 0);
    variable expected_word : std_logic_vector(35 downto 0);
    variable count, errors : natural := 0;
    variable matches : boolean;
  begin
    write(row, string'("n,input_word,expected_word,actual_word,equal"));
    writeline(results, row);

    -- Let the global reset finish. Launch on the falling edge immediately
    -- before the enabled rising edge, then advance by one sample (50 ns).
    wait for STARTUP_NS * 1 ns;
    wait until falling_edge(clk);
    while not endfile(inputs) loop
      assert not endfile(expected) report "Missing reference word" severity failure;
      readline(inputs, input_row);
      readline(expected, expected_row);
      hread(input_row, input_word);
      hread(expected_row, expected_word);
      x <= input_word;
      wait for 1 ns;
      matches := not is_x(y) and y = expected_word;
      if not matches then
        errors := errors + 1;
        if errors <= 10 then
          report "Mismatch at sample " & integer'image(count) & ": expected "
                 & to_hstring(expected_word) & ", actual " & to_hstring(y) severity warning;
        end if;
      end if;
      write(row, count);
      write(row, ',' & to_hstring(input_word) & ',' & to_hstring(expected_word) & ',' & to_hstring(y) & ',');
      if matches then write(row, character'('1')); else write(row, character'('0')); end if;
      writeline(results, row);
      count := count + 1;
      wait until falling_edge(clk);
      wait until falling_edge(clk);
    end loop;
    report "A0_NETLIST_CHECK samples=" & integer'image(count) & " errors=" & integer'image(errors);
    assert count = 2064 and endfile(expected) and errors = 0
      report "A0 netlist comparison failed" severity failure;
    report "A0_NETLIST_VALIDATION_PASS";
    finish;
    wait;
  end process;
end architecture;
