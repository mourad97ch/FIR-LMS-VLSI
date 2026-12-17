library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- Variante VHDL directe, PAS du HDL genere par Model Composer.
-- Fix16,14 ; mu=1/4 ; sortie pleine precision Fix36,28.
entity a1_lms is
  port(clk, reset, ce : in std_logic;
       x, d : in signed(15 downto 0);
       y : out signed(35 downto 0);
       e : out signed(15 downto 0);
       w0_next,w1_next,w2_next,w3_next,w4_next : out signed(15 downto 0));
end;
architecture rtl of a1_lms is
  type words is array(0 to 4) of signed(15 downto 0);
  signal taps, state_w, next_w : words := (others=>(others=>'0'));
  signal error_q : signed(15 downto 0);
  -- Arrondi au plus proche, egalites loin de zero, puis saturation 16 bits.
  -- Limites du generic : source < 2^47 dans cette architecture.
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
        state_w<=(others=>(others=>'0'));
      elsif ce='1' then
        for k in 1 to 4 loop taps(k)<=taps(k-1);end loop;
        state_w<=next_w;
      end if;
    end if;
  end process;
  fir:process(all)
    variable acc : signed(35 downto 0);
    variable product : signed(31 downto 0);
    variable yq : signed(15 downto 0);
    variable diff : signed(16 downto 0);
  begin
    acc:=(others=>'0');
    for k in 0 to 4 loop
      product:=taps(k)*state_w(k);acc:=acc+resize(product,36);
    end loop;
    y<=acc;yq:=round_sat(acc,14);
    diff:=resize(d,17)-resize(yq,17);
    error_q<=round_sat(diff,0);
  end process;
  e<=error_q;
  adapt:for k in 0 to 4 generate
    process(all)
      variable correction : signed(31 downto 0);
      variable update_value : signed(47 downto 0);
    begin
      correction:=error_q*taps(k);
      -- mu=1/4 : nouvel entier W = round(W + E*X/2^16).
      update_value:=shift_left(resize(state_w(k),48),16)+resize(correction,48);
      next_w(k)<=round_sat(update_value,16);
    end process;
  end generate;
  w0_next<=next_w(0);w1_next<=next_w(1);w2_next<=next_w(2);
  w3_next<=next_w(3);w4_next<=next_w(4);
end;
