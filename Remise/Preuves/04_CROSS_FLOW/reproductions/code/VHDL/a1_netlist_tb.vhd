library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
use std.env.all;

entity a1_netlist_tb is
  generic (DATA_DIR : string := ".");
end entity;

architecture test of a1_netlist_tb is
  signal clk   : std_logic := '0';
  signal reset : std_logic := '1';
  signal ce    : std_logic := '0';
  signal x, d  : std_logic_vector(15 downto 0) := (others => '0');
  signal y     : std_logic_vector(35 downto 0);
  signal e     : std_logic_vector(15 downto 0);

  type weight_vector is array (0 to 4) of std_logic_vector(15 downto 0);
  signal weights : weight_vector;

  -- Convert a signed vector to decimal without narrowing it to INTEGER.
  procedure write_signed_decimal(variable row : inout line; value : signed) is
    variable magnitude : unsigned(value'length-1 downto 0);
    variable digits    : string(1 to value'length);
    variable first     : natural := digits'right;
  begin
    if value(value'left) = '1' then
      write(row, character'('-'));
      magnitude := unsigned(-value);
    else
      magnitude := unsigned(value);
    end if;
    loop
      digits(first) := character'val(character'pos('0') + to_integer(magnitude rem 10));
      magnitude := magnitude / 10;
      exit when magnitude = 0;
      first := first - 1;
    end loop;
    write(row, digits(first to digits'right));
  end procedure;
begin
  clk <= not clk after 12.5 ns;
  dut : entity work.a1_lms_netlist
    port map (
      clk => clk, reset => reset, ce => ce, x => x, d => d, y => y, e => e,
      w0_next => weights(0), w1_next => weights(1), w2_next => weights(2),
      w3_next => weights(3), w4_next => weights(4)
    );

  stimulus : process
    file vectors : text open read_mode is DATA_DIR & "/vectors.txt";
    file results : text open write_mode is DATA_DIR & "/common_netlist_results.csv";
    variable input_row, output_row : line;
    variable x_i, d_i, y_hi, y_lo, e_i : integer;
    type integer_weights is array (0 to 4) of integer;
    variable expected_weights : integer_weights;
    variable expected_y : signed(35 downto 0);
    variable count, errors : natural := 0;
    variable mismatch : boolean;
  begin
    write(output_row, string'("n,y_raw,e_raw,w0_raw,w1_raw,w2_raw,w3_raw,w4_raw"));
    writeline(results, output_row);

    wait for 200 ns;
    wait until rising_edge(clk);
    wait for 1 ns;
    reset <= '0';

    while not endfile(vectors) loop
      readline(vectors, input_row);
      read(input_row, x_i);
      read(input_row, d_i);
      read(input_row, y_hi);
      read(input_row, y_lo);
      read(input_row, e_i);
      for k in expected_weights'range loop
        read(input_row, expected_weights(k));
      end loop;

      wait until falling_edge(clk);
      x  <= std_logic_vector(to_signed(x_i, x'length));
      d  <= std_logic_vector(to_signed(d_i, d'length));
      ce <= '1';
      expected_y := shift_left(to_signed(y_hi, y'length), 16) + to_signed(y_lo, y'length);
      wait for 5 ns;
      mismatch := y /= std_logic_vector(expected_y)
                  or e /= std_logic_vector(to_signed(e_i, e'length));
      for k in weights'range loop
        mismatch := mismatch or weights(k) /= std_logic_vector(to_signed(expected_weights(k), 16));
      end loop;
      if mismatch then
        errors := errors + 1;
        if errors <= 4 then
          report "DIFFERENCE sample=" & integer'image(count) & " y=" & to_hstring(y)
                 & " expected=" & to_hstring(std_logic_vector(expected_y)) severity warning;
        end if;
      end if;

      assert not is_x(y) and not is_x(e) report "Unknown output value" severity failure;
      write(output_row, count);
      write(output_row, ',');
      write_signed_decimal(output_row, signed(y));
      write(output_row, ',');
      write_signed_decimal(output_row, signed(e));
      for k in weights'range loop
        assert not is_x(weights(k)) report "Unknown weight value" severity failure;
        write(output_row, ',');
        write_signed_decimal(output_row, signed(weights(k)));
      end loop;
      writeline(results, output_row);

      count := count + 1;
      wait until rising_edge(clk);
      wait for 1 ns;
      ce <= '0';
      wait until rising_edge(clk);
      wait for 1 ns;
    end loop;

    report "A1_NETLIST_CHECK samples=" & integer'image(count) & " errors=" & integer'image(errors);
    assert count = 2000 and errors = 0 report "A1 VHDL netlist mismatch" severity failure;
    report "A1_NETLIST_PASS_REFERENCE";
    finish;
    wait;
  end process;
end architecture;
