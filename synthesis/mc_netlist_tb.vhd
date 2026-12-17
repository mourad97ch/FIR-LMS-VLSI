library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
use std.env.all;

entity mc_netlist_tb is
  generic (
    ARCHITECTURE_NUMBER : natural := 1;
    STARTUP_NS : natural := 200
  );
end entity;

architecture test of mc_netlist_tb is
  signal clk : std_logic := '0';
  signal x, d : std_logic_vector(15 downto 0) := (others => '0');
  signal y : std_logic_vector(35 downto 0);
  signal e : std_logic_vector(15 downto 0);
  type weights_type is array (0 to 4) of std_logic_vector(15 downto 0);
  type vector_row is array (0 to 9) of integer;
  signal weights : weights_type;

  constant prefix : string := "A" & integer'image(ARCHITECTURE_NUMBER);
  constant latency : natural := boolean'pos(ARCHITECTURE_NUMBER = 3);
  component A1_MC_netlist is
    port (clk : in std_logic;
          gw_x, gw_d : in std_logic_vector(15 downto 0);
          gw_out_y : out std_logic_vector(35 downto 0);
          gw_out_e, gw_out_w0, gw_out_w1, gw_out_w2, gw_out_w3, gw_out_w4 :
            out std_logic_vector(15 downto 0));
  end component;
  component A2_MC_netlist is
    port (clk : in std_logic;
          gw_x, gw_d : in std_logic_vector(15 downto 0);
          gw_out_y : out std_logic_vector(35 downto 0);
          gw_out_e, gw_out_w0, gw_out_w1, gw_out_w2, gw_out_w3, gw_out_w4 :
            out std_logic_vector(15 downto 0));
  end component;
  component A3_MC_netlist is
    port (clk : in std_logic;
          gw_x, gw_d : in std_logic_vector(15 downto 0);
          gw_out_y : out std_logic_vector(35 downto 0);
          gw_out_e, gw_out_w0, gw_out_w1, gw_out_w2, gw_out_w3, gw_out_w4 :
            out std_logic_vector(15 downto 0));
  end component;

begin
  clk <= not clk after 12.5 ns;

  arch_a1 : if ARCHITECTURE_NUMBER = 1 generate
    dut : A1_MC_netlist
      port map (clk, x, d, y, e, weights(0), weights(1), weights(2), weights(3), weights(4));
  end generate;

  arch_a2 : if ARCHITECTURE_NUMBER = 2 generate
    dut : A2_MC_netlist
      port map (clk, x, d, y, e, weights(0), weights(1), weights(2), weights(3), weights(4));
  end generate;

  arch_a3 : if ARCHITECTURE_NUMBER = 3 generate
    dut : A3_MC_netlist
      port map (clk, x, d, y, e, weights(0), weights(1), weights(2), weights(3), weights(4));
  end generate;

  stimulus : process
    file vectors : text open read_mode is "vectors.txt";
    file results : text open write_mode is prefix & "_MC_netlist_results.csv";
    variable input_row, output_row : line;
    variable vector : vector_row;
    variable expected_y : signed(35 downto 0);
    variable count, errors : natural := 0;
    variable matches : boolean;
  begin
    assert ARCHITECTURE_NUMBER >= 1 and ARCHITECTURE_NUMBER <= 3
      report "Expected architecture A1, A2 or A3" severity failure;
    write(output_row, string'("n,y_word,e_word,w0_word,w1_word,w2_word,w3_word,w4_word,equal"));
    writeline(results, output_row);

    -- The model accepts one sample on every second rising edge.
    wait for STARTUP_NS * 1 ns;
    wait until falling_edge(clk);
    while not endfile(vectors) loop
      readline(vectors, input_row);
      for i in vector'range loop
        read(input_row, vector(i));
      end loop;

      x <= std_logic_vector(to_signed(vector(0), x'length));
      d <= std_logic_vector(to_signed(vector(1), d'length));
      expected_y := shift_left(to_signed(vector(2), y'length), 16)
                    + to_signed(vector(3), y'length);
      wait for 5 ns;
      matches := y = std_logic_vector(expected_y)
                 and e = std_logic_vector(to_signed(vector(4), e'length));
      for i in weights'range loop
        matches := matches and weights(i) = std_logic_vector(to_signed(vector(5 + i), 16));
      end loop;
      if not matches then
        errors := errors + 1;
        if errors <= 5 then
          report "Mismatch at sample " & integer'image(count) & ": expected "
                 & to_hstring(expected_y) & ", actual " & to_hstring(y) severity warning;
        end if;
      end if;
      if count >= latency then
        write(output_row, count - latency);
        write(output_row, ',' & to_hstring(y) & ',' & to_hstring(e));
        for i in weights'range loop
          write(output_row, ',' & to_hstring(weights(i)));
        end loop;
        write(output_row, ',');
        if matches then write(output_row, character'('1')); else write(output_row, character'('0')); end if;
        writeline(results, output_row);
      end if;
      count := count + 1;
      wait until falling_edge(clk);
      wait until falling_edge(clk);
    end loop;
    report prefix & "_MC_NETLIST_CHECK raw=" & integer'image(count) & " errors=" & integer'image(errors);
    assert count = 2000 + latency and errors = 0 report "MC netlist comparison failed" severity failure;
    report prefix & "_MC_NETLIST_PASS_REFERENCE";
    finish;
    wait;
  end process;
end architecture;

entity a1_mc_netlist_tb is
end entity;

architecture test of a1_mc_netlist_tb is
begin
  bench : entity work.mc_netlist_tb
    generic map (ARCHITECTURE_NUMBER => 1);
end architecture;

entity a2_mc_netlist_tb is
end entity;

architecture test of a2_mc_netlist_tb is
begin
  bench : entity work.mc_netlist_tb
    generic map (ARCHITECTURE_NUMBER => 2);
end architecture;

entity a3_mc_netlist_tb is
end entity;

architecture test of a3_mc_netlist_tb is
begin
  bench : entity work.mc_netlist_tb
    generic map (ARCHITECTURE_NUMBER => 3);
end architecture;
