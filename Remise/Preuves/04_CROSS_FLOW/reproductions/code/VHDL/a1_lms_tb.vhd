library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
use std.env.all;

entity a1_lms_tb is
  generic(DATA_DIR:string:=".");
end;
architecture sim of a1_lms_tb is
  signal clk:std_logic:='0';signal reset:std_logic:='1';signal ce:std_logic:='0';
  signal x,d,e:signed(15 downto 0):=(others=>'0');
  signal y:signed(35 downto 0);
  type words is array(0 to 4) of signed(15 downto 0);
  signal wn:words;
begin
  clk<=not clk after 12.5 ns;
  dut:entity work.a1_lms port map(clk,reset,ce,x,d,y,e,wn(0),wn(1),wn(2),wn(3),wn(4));
  process
    file f:text open read_mode is DATA_DIR & "/vectors.txt";
    variable l:line;variable xi,di,ei,wi:integer;
    variable yhi,ylo:integer;variable expected_y:signed(35 downto 0);
    variable count,errors:integer:=0;
  begin
    wait until rising_edge(clk);wait for 1 ns;reset<='0';
    while not endfile(f) loop
      wait until falling_edge(clk);
      readline(f,l);read(l,xi);read(l,di);read(l,yhi);read(l,ylo);read(l,ei);
      x<=to_signed(xi,16);d<=to_signed(di,16);ce<='1';
      expected_y:=shift_left(to_signed(yhi,36),16)+to_signed(ylo,36);
      wait for 5 ns;
      if y/=expected_y or e/=to_signed(ei,16) then errors:=errors+1;end if;
      for k in 0 to 4 loop
        read(l,wi);if wn(k)/=to_signed(wi,16) then errors:=errors+1;end if;
      end loop;
      count:=count+1;
      wait until rising_edge(clk);wait for 1 ns;ce<='0';
      -- Un cycle inactif : Ts = 50 ns avec Tclk = 25 ns.
      wait until rising_edge(clk);wait for 1 ns;
    end loop;
    report "A1_RTL_CHECK samples=" & integer'image(count) & " errors=" & integer'image(errors);
    assert count=2000 and errors=0 report "A1 RTL validation failed" severity failure;
    report "A1_RTL_PASS_REFERENCE";
    stop;wait;
  end process;
end;
