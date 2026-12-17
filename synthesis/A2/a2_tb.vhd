library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
use std.env.all;

entity a2_tb is
  generic (USE_NETLIST : boolean := false);
end entity;

architecture test of a2_tb is
  signal clk : std_logic := '0';
  signal reset : std_logic := '1';
  signal ce : std_logic := '0';
  signal x, d : signed(15 downto 0) := (others => '0');
  signal y : signed(35 downto 0);
  signal e : signed(15 downto 0);
  type weights_type is array (0 to 4) of signed(15 downto 0);
  signal weights : weights_type;

  component a2_rla_netlist is
    port (clk, reset, ce : in std_logic;
          x, d : in std_logic_vector(15 downto 0);
          y : out std_logic_vector(35 downto 0);
          e, w0_next, w1_next, w2_next, w3_next, w4_next : out std_logic_vector(15 downto 0));
  end component;

  -- TEXTIO's INTEGER cannot represent all signed 36-bit output words.
  procedure read_output(variable row : inout line; value : out signed) is
    variable c : character;
    variable good, negative : boolean;
    variable magnitude : signed(value'range) := (others => '0');
  begin
    loop
      read(row, c, good);
      assert good report "Missing output reference" severity failure;
      exit when c /= ' ' and c /= character'val(9);
    end loop;
    negative := c = '-';
    if negative then read(row, c, good); end if;
    assert good and c >= '0' and c <= '9' report "Invalid output reference" severity failure;
    while good and c >= '0' and c <= '9' loop
      magnitude := shift_left(magnitude, 3) + shift_left(magnitude, 1)
                   + (character'pos(c) - character'pos('0'));
      read(row, c, good);
    end loop;
    if negative then value := -magnitude; else value := magnitude; end if;
  end procedure;

  procedure write_output(variable row : inout line; value : signed) is
    variable magnitude : unsigned(value'range);
    variable digits : string(1 to value'length);
    variable first : natural := digits'right;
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

  rtl_simulation : if not USE_NETLIST generate
    dut : entity work.a2_rla
      port map (clk, reset, ce, x, d, y, e, weights(0), weights(1), weights(2), weights(3), weights(4));
  end generate;

  netlist_simulation : if USE_NETLIST generate
    signal net_y : std_logic_vector(35 downto 0);
    signal net_e, net_w0, net_w1, net_w2, net_w3, net_w4 : std_logic_vector(15 downto 0);
  begin
    dut : a2_rla_netlist
      port map (clk, reset, ce, std_logic_vector(x), std_logic_vector(d),
                net_y, net_e, net_w0, net_w1, net_w2, net_w3, net_w4);
    y <= signed(net_y);
    e <= signed(net_e);
    weights <= (signed(net_w0), signed(net_w1), signed(net_w2), signed(net_w3), signed(net_w4));
  end generate;

  stimulus : process
    file vectors : text open read_mode is "vectors_XSIM.txt";
    file results : text open write_mode is "A2_RTL_observations.csv";
    variable input_row, row : line;
    variable x_i, d_i, e_i, weight_i : integer;
    variable expected_y : signed(y'range);
    variable expected_weights : weights_type;
    variable count, errors : natural := 0;
    variable matches : boolean;
  begin
    write(row, string'("row,y_int,e_int,w0_int,w1_int,w2_int,w3_int,w4_int"));
    writeline(results, row);
    for i in 1 to 10 loop
      wait until rising_edge(clk);
    end loop;
    for n in 0 to 2079 loop
      if n = 0 or n = 2000 or n = 2016 then
        wait until falling_edge(clk);
        reset <= '1';
        ce <= '0';
        wait until rising_edge(clk);
      end if;
      wait until falling_edge(clk);

      assert not endfile(vectors) report "Incomplete A2 vector file" severity failure;
      readline(vectors, input_row);
      read(input_row, x_i);
      read(input_row, d_i);
      read_output(input_row, expected_y);
      read(input_row, e_i);
      for i in expected_weights'range loop
        read(input_row, weight_i);
        expected_weights(i) := to_signed(weight_i, 16);
      end loop;
      reset <= '0';
      ce <= '1';
      x <= to_signed(x_i, x'length);
      d <= to_signed(d_i, d'length);

      -- Sample the combinational outputs before this edge updates the state.
      wait until rising_edge(clk);
      assert not is_x(std_logic_vector(y)) and not is_x(std_logic_vector(e))
        report "Unknown A2 output" severity failure;
      matches := y = expected_y and e = to_signed(e_i, e'length) and weights = expected_weights;
      if not matches then
        errors := errors + 1;
        if errors <= 8 then
          report "A2 mismatch at row " & integer'image(n) & ": expected y="
                 & to_hstring(expected_y) & ", actual y=" & to_hstring(y) severity warning;
        end if;
      end if;
      write(row, n);
      write(row, ',');
      write_output(row, y);
      write(row, ',');
      write(row, to_integer(e));
      for i in weights'range loop
        assert not is_x(std_logic_vector(weights(i))) report "Unknown A2 weight" severity failure;
        write(row, ',');
        write(row, to_integer(weights(i)));
      end loop;
      writeline(results, row);
      count := count + 1;
      wait until falling_edge(clk);
      ce <= '0';
      wait until rising_edge(clk);
    end loop;
    report "A2 CHECK: samples=" & integer'image(count) & " errors=" & integer'image(errors);
    assert count = 2080 and endfile(vectors) and errors = 0 report "A2 comparison failed" severity failure;
    report "A2 PASS: 2000 common + 16 impulse + 64 limit vectors, zero mismatches";
    finish;
    wait;
  end process;
end architecture;

entity a2_tb_netlist is
end entity;

architecture test of a2_tb_netlist is
begin
  bench : entity work.a2_tb
    generic map (USE_NETLIST => true);
end architecture;
