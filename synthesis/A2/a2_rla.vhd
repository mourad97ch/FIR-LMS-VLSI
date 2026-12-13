library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity a2_rla is
  port(clk, reset, ce : in std_logic;
       x, d : in signed(15 downto 0);
       y : out signed(35 downto 0);
       e : out signed(15 downto 0);
       w0_next,w1_next,w2_next,w3_next,w4_next : out signed(15 downto 0));
end;

architecture rtl of a2_rla is
  type words is array(0 to 4) of signed(15 downto 0);
  type weights is array(1 to 3) of words;
  type products is array(0 to 4) of signed(31 downto 0);
  type gradients is array(2 to 6) of products;
  type sums is array(0 to 4) of signed(33 downto 0);
  signal taps, taps_age1, next_w : words := (others=>(others=>'0'));
  signal state_w : weights := (others=>(others=>(others=>'0')));
  signal gradient : gradients := (others=>(others=>(others=>'0')));
  signal sum_age5 : sums := (others=>(others=>'0'));
  signal error_q, error_age1 : signed(15 downto 0) := (others=>'0');
  function round_sat(v : signed; shift : natural) return signed is
    variable wide, mag, rounded : signed(63 downto 0);
  begin
    wide:=resize(v,64);
    if shift=0 then rounded:=wide;
    else
      if wide<0 then mag:=-wide;else mag:=wide;end if;
      mag:=mag+shift_left(to_signed(1,64),shift-1);
      rounded:=shift_right(mag,shift);
      if wide<0 then rounded:=-rounded;end if;
    end if;
    if rounded>to_signed(32767,64) then return to_signed(32767,16);
    elsif rounded<to_signed(-32768,64) then return to_signed(-32768,16);
    else return resize(rounded,16);end if;
  end;
begin
  taps(0)<=x;
  process(clk)
  begin
    if rising_edge(clk) then
      if reset='1' then
        taps(1 to 4)<=(others=>(others=>'0'));
        taps_age1<=(others=>(others=>'0'));
        error_age1<=(others=>'0');
        state_w<=(others=>(others=>(others=>'0')));
        gradient<=(others=>(others=>(others=>'0')));
        sum_age5<=(others=>(others=>'0'));
      elsif ce='1' then
        taps(1 to 4)<=taps(0 to 3);
        taps_age1<=taps;
        error_age1<=error_q;
        state_w(1)<=next_w;
        state_w(2 to 3)<=state_w(1 to 2);
        gradient(3 to 6)<=gradient(2 to 5);
        for k in 0 to 4 loop
          gradient(2)(k)<=error_age1*taps_age1(k);
          sum_age5(k)<=resize(gradient(4)(k),34)
                     +resize(gradient(5)(k),34)+resize(gradient(6)(k),34);
        end loop;
      end if;
    end if;
  end process;

  fir: process(all)
    variable acc : signed(35 downto 0);
    variable diff : signed(16 downto 0);
  begin
    acc:=(others=>'0');
    for k in 0 to 4 loop
      acc:=acc+resize(taps(k)*state_w(3)(k),36);
    end loop;
    y<=acc;
    diff:=resize(d,17)-resize(round_sat(acc,14),17);
    error_q<=round_sat(diff,0);
  end process;

  e<=error_q;
  update_weights: for k in 0 to 4 generate
    next_w(k)<=round_sat(shift_left(resize(state_w(3)(k),35),16)
                         +resize(sum_age5(k),35),16);
  end generate;
  w0_next<=next_w(0);w1_next<=next_w(1);w2_next<=next_w(2);
  w3_next<=next_w(3);w4_next<=next_w(4);
end;
