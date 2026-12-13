-- Generated from Simulink block 
library IEEE;
use IEEE.std_logic_1164.all;
library xil_defaultlib;
entity dut_a1_stub is
  port (
    gw_d : in std_logic_vector( 16-1 downto 0 );
    gw_x : in std_logic_vector( 16-1 downto 0 );
    clk : in std_logic;
    gw_out_e : out std_logic_vector( 16-1 downto 0 );
    gw_out_w0 : out std_logic_vector( 16-1 downto 0 );
    gw_out_w1 : out std_logic_vector( 16-1 downto 0 );
    gw_out_w2 : out std_logic_vector( 16-1 downto 0 );
    gw_out_w3 : out std_logic_vector( 16-1 downto 0 );
    gw_out_w4 : out std_logic_vector( 16-1 downto 0 );
    gw_out_y : out std_logic_vector( 36-1 downto 0 )
  );
end dut_a1_stub;
architecture structural of dut_a1_stub is 
begin
  sysgen_dut : entity xil_defaultlib.dut_a1 
  port map (
    gw_d => gw_d,
    gw_x => gw_x,
    clk => clk,
    gw_out_e => gw_out_e,
    gw_out_w0 => gw_out_w0,
    gw_out_w1 => gw_out_w1,
    gw_out_w2 => gw_out_w2,
    gw_out_w3 => gw_out_w3,
    gw_out_w4 => gw_out_w4,
    gw_out_y => gw_out_y
  );
end structural;
