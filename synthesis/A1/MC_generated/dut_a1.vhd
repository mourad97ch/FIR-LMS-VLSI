-- Generated from Simulink block A1_LMS/DUT_A1/FIR
library IEEE;
use IEEE.std_logic_1164.all;
library xil_defaultlib;
use xil_defaultlib.conv_pkg.all;
entity dut_a1_fir is
  port (
    x0 : in std_logic_vector( 16-1 downto 0 );
    x1 : in std_logic_vector( 16-1 downto 0 );
    x2 : in std_logic_vector( 16-1 downto 0 );
    x3 : in std_logic_vector( 16-1 downto 0 );
    x4 : in std_logic_vector( 16-1 downto 0 );
    w0 : in std_logic_vector( 16-1 downto 0 );
    w1 : in std_logic_vector( 16-1 downto 0 );
    w2 : in std_logic_vector( 16-1 downto 0 );
    w3 : in std_logic_vector( 16-1 downto 0 );
    w4 : in std_logic_vector( 16-1 downto 0 );
    clk_2 : in std_logic;
    ce_2 : in std_logic;
    y : out std_logic_vector( 36-1 downto 0 )
  );
end dut_a1_fir;
architecture structural of dut_a1_fir is 
  signal somme3_s_net : std_logic_vector( 35-1 downto 0 );
  signal p3_p_net : std_logic_vector( 32-1 downto 0 );
  signal somme1_s_net : std_logic_vector( 33-1 downto 0 );
  signal somme2_s_net : std_logic_vector( 34-1 downto 0 );
  signal p4_p_net : std_logic_vector( 32-1 downto 0 );
  signal gw_x_net : std_logic_vector( 16-1 downto 0 );
  signal retard_x3_q_net : std_logic_vector( 16-1 downto 0 );
  signal retard_x2_q_net : std_logic_vector( 16-1 downto 0 );
  signal etat_w1_q_net : std_logic_vector( 16-1 downto 0 );
  signal etat_w2_q_net : std_logic_vector( 16-1 downto 0 );
  signal retard_x1_q_net : std_logic_vector( 16-1 downto 0 );
  signal retard_x4_q_net : std_logic_vector( 16-1 downto 0 );
  signal etat_w3_q_net : std_logic_vector( 16-1 downto 0 );
  signal etat_w4_q_net : std_logic_vector( 16-1 downto 0 );
  signal clk_net : std_logic;
  signal etat_w0_q_net : std_logic_vector( 16-1 downto 0 );
  signal somme4_s_net : std_logic_vector( 36-1 downto 0 );
  signal ce_net : std_logic;
  signal p0_p_net : std_logic_vector( 32-1 downto 0 );
  signal p1_p_net : std_logic_vector( 32-1 downto 0 );
  signal p2_p_net : std_logic_vector( 32-1 downto 0 );
begin
  y <= somme4_s_net;
  gw_x_net <= x0;
  retard_x1_q_net <= x1;
  retard_x2_q_net <= x2;
  retard_x3_q_net <= x3;
  retard_x4_q_net <= x4;
  etat_w0_q_net <= w0;
  etat_w1_q_net <= w1;
  etat_w2_q_net <= w2;
  etat_w3_q_net <= w3;
  etat_w4_q_net <= w4;
  clk_net <= clk_2;
  ce_net <= ce_2;
  p0 : entity xil_defaultlib.dut_a1_xlmult 
  generic map (
    a_arith => xlSigned,
    a_bin_pt => 14,
    a_width => 16,
    b_arith => xlSigned,
    b_bin_pt => 14,
    b_width => 16,
    c_a_type => 0,
    c_a_width => 16,
    c_b_type => 0,
    c_b_width => 16,
    c_baat => 16,
    c_output_width => 32,
    c_type => 0,
    core_name0 => "dut_a1_mult_gen_v12_0_i0",
    extra_registers => 0,
    multsign => 2,
    overflow => 1,
    p_arith => xlSigned,
    p_bin_pt => 28,
    p_width => 32,
    quantization => 1
  )
  port map (
    clr => '0',
    core_clr => '1',
    en => "1",
    rst => "0",
    a => gw_x_net,
    b => etat_w0_q_net,
    clk => clk_net,
    ce => ce_net,
    core_clk => clk_net,
    core_ce => ce_net,
    p => p0_p_net
  );
  p1 : entity xil_defaultlib.dut_a1_xlmult 
  generic map (
    a_arith => xlSigned,
    a_bin_pt => 14,
    a_width => 16,
    b_arith => xlSigned,
    b_bin_pt => 14,
    b_width => 16,
    c_a_type => 0,
    c_a_width => 16,
    c_b_type => 0,
    c_b_width => 16,
    c_baat => 16,
    c_output_width => 32,
    c_type => 0,
    core_name0 => "dut_a1_mult_gen_v12_0_i0",
    extra_registers => 0,
    multsign => 2,
    overflow => 1,
    p_arith => xlSigned,
    p_bin_pt => 28,
    p_width => 32,
    quantization => 1
  )
  port map (
    clr => '0',
    core_clr => '1',
    en => "1",
    rst => "0",
    a => retard_x1_q_net,
    b => etat_w1_q_net,
    clk => clk_net,
    ce => ce_net,
    core_clk => clk_net,
    core_ce => ce_net,
    p => p1_p_net
  );
  p2 : entity xil_defaultlib.dut_a1_xlmult 
  generic map (
    a_arith => xlSigned,
    a_bin_pt => 14,
    a_width => 16,
    b_arith => xlSigned,
    b_bin_pt => 14,
    b_width => 16,
    c_a_type => 0,
    c_a_width => 16,
    c_b_type => 0,
    c_b_width => 16,
    c_baat => 16,
    c_output_width => 32,
    c_type => 0,
    core_name0 => "dut_a1_mult_gen_v12_0_i0",
    extra_registers => 0,
    multsign => 2,
    overflow => 1,
    p_arith => xlSigned,
    p_bin_pt => 28,
    p_width => 32,
    quantization => 1
  )
  port map (
    clr => '0',
    core_clr => '1',
    en => "1",
    rst => "0",
    a => retard_x2_q_net,
    b => etat_w2_q_net,
    clk => clk_net,
    ce => ce_net,
    core_clk => clk_net,
    core_ce => ce_net,
    p => p2_p_net
  );
  p3 : entity xil_defaultlib.dut_a1_xlmult 
  generic map (
    a_arith => xlSigned,
    a_bin_pt => 14,
    a_width => 16,
    b_arith => xlSigned,
    b_bin_pt => 14,
    b_width => 16,
    c_a_type => 0,
    c_a_width => 16,
    c_b_type => 0,
    c_b_width => 16,
    c_baat => 16,
    c_output_width => 32,
    c_type => 0,
    core_name0 => "dut_a1_mult_gen_v12_0_i0",
    extra_registers => 0,
    multsign => 2,
    overflow => 1,
    p_arith => xlSigned,
    p_bin_pt => 28,
    p_width => 32,
    quantization => 1
  )
  port map (
    clr => '0',
    core_clr => '1',
    en => "1",
    rst => "0",
    a => retard_x3_q_net,
    b => etat_w3_q_net,
    clk => clk_net,
    ce => ce_net,
    core_clk => clk_net,
    core_ce => ce_net,
    p => p3_p_net
  );
  p4 : entity xil_defaultlib.dut_a1_xlmult 
  generic map (
    a_arith => xlSigned,
    a_bin_pt => 14,
    a_width => 16,
    b_arith => xlSigned,
    b_bin_pt => 14,
    b_width => 16,
    c_a_type => 0,
    c_a_width => 16,
    c_b_type => 0,
    c_b_width => 16,
    c_baat => 16,
    c_output_width => 32,
    c_type => 0,
    core_name0 => "dut_a1_mult_gen_v12_0_i0",
    extra_registers => 0,
    multsign => 2,
    overflow => 1,
    p_arith => xlSigned,
    p_bin_pt => 28,
    p_width => 32,
    quantization => 1
  )
  port map (
    clr => '0',
    core_clr => '1',
    en => "1",
    rst => "0",
    a => retard_x4_q_net,
    b => etat_w4_q_net,
    clk => clk_net,
    ce => ce_net,
    core_clk => clk_net,
    core_ce => ce_net,
    p => p4_p_net
  );
  somme1 : entity xil_defaultlib.sysgen_addsub_35b73b1e50 
  port map (
    clr => '0',
    a => p0_p_net,
    b => p1_p_net,
    clk => clk_net,
    ce => ce_net,
    s => somme1_s_net
  );
  somme2 : entity xil_defaultlib.sysgen_addsub_4ba9a21d2e 
  port map (
    clr => '0',
    a => somme1_s_net,
    b => p2_p_net,
    clk => clk_net,
    ce => ce_net,
    s => somme2_s_net
  );
  somme3 : entity xil_defaultlib.sysgen_addsub_9c375fef68 
  port map (
    clr => '0',
    a => somme2_s_net,
    b => p3_p_net,
    clk => clk_net,
    ce => ce_net,
    s => somme3_s_net
  );
  somme4 : entity xil_defaultlib.sysgen_addsub_3b2aa1e246 
  port map (
    clr => '0',
    a => somme3_s_net,
    b => p4_p_net,
    clk => clk_net,
    ce => ce_net,
    s => somme4_s_net
  );
end structural;
-- Generated from Simulink block A1_LMS/DUT_A1/Mise_a_jour_LMS
library IEEE;
use IEEE.std_logic_1164.all;
library xil_defaultlib;
use xil_defaultlib.conv_pkg.all;
entity dut_a1_mise_a_jour_lms is
  port (
    x0 : in std_logic_vector( 16-1 downto 0 );
    x1 : in std_logic_vector( 16-1 downto 0 );
    x2 : in std_logic_vector( 16-1 downto 0 );
    x3 : in std_logic_vector( 16-1 downto 0 );
    x4 : in std_logic_vector( 16-1 downto 0 );
    mu_e : in std_logic_vector( 32-1 downto 0 );
    clk_2 : in std_logic;
    ce_2 : in std_logic;
    w0_ancien : out std_logic_vector( 16-1 downto 0 );
    w1_ancien : out std_logic_vector( 16-1 downto 0 );
    w2_ancien : out std_logic_vector( 16-1 downto 0 );
    w3_ancien : out std_logic_vector( 16-1 downto 0 );
    w4_ancien : out std_logic_vector( 16-1 downto 0 );
    w0_nouveau : out std_logic_vector( 16-1 downto 0 );
    w1_nouveau : out std_logic_vector( 16-1 downto 0 );
    w2_nouveau : out std_logic_vector( 16-1 downto 0 );
    w3_nouveau : out std_logic_vector( 16-1 downto 0 );
    w4_nouveau : out std_logic_vector( 16-1 downto 0 )
  );
end dut_a1_mise_a_jour_lms;
architecture structural of dut_a1_mise_a_jour_lms is 
  signal ce_net : std_logic;
  signal clk_net : std_logic;
  signal addition_w0_s_net : std_logic_vector( 49-1 downto 0 );
  signal addition_w1_s_net : std_logic_vector( 49-1 downto 0 );
  signal addition_w2_s_net : std_logic_vector( 49-1 downto 0 );
  signal correction0_p_net : std_logic_vector( 48-1 downto 0 );
  signal correction1_p_net : std_logic_vector( 48-1 downto 0 );
  signal addition_w4_s_net : std_logic_vector( 49-1 downto 0 );
  signal correction2_p_net : std_logic_vector( 48-1 downto 0 );
  signal mu_e_p_net : std_logic_vector( 32-1 downto 0 );
  signal addition_w3_s_net : std_logic_vector( 49-1 downto 0 );
  signal correction4_p_net : std_logic_vector( 48-1 downto 0 );
  signal correction3_p_net : std_logic_vector( 48-1 downto 0 );
  signal etat_w0_q_net : std_logic_vector( 16-1 downto 0 );
  signal etat_w1_q_net : std_logic_vector( 16-1 downto 0 );
  signal etat_w3_q_net : std_logic_vector( 16-1 downto 0 );
  signal etat_w4_q_net : std_logic_vector( 16-1 downto 0 );
  signal q_w0_dout_net : std_logic_vector( 16-1 downto 0 );
  signal q_w1_dout_net : std_logic_vector( 16-1 downto 0 );
  signal q_w2_dout_net : std_logic_vector( 16-1 downto 0 );
  signal etat_w2_q_net : std_logic_vector( 16-1 downto 0 );
  signal retard_x1_q_net : std_logic_vector( 16-1 downto 0 );
  signal q_w4_dout_net : std_logic_vector( 16-1 downto 0 );
  signal retard_x2_q_net : std_logic_vector( 16-1 downto 0 );
  signal retard_x3_q_net : std_logic_vector( 16-1 downto 0 );
  signal retard_x4_q_net : std_logic_vector( 16-1 downto 0 );
  signal q_w3_dout_net : std_logic_vector( 16-1 downto 0 );
  signal gw_x_net : std_logic_vector( 16-1 downto 0 );
begin
  w0_ancien <= etat_w0_q_net;
  w1_ancien <= etat_w1_q_net;
  w2_ancien <= etat_w2_q_net;
  w3_ancien <= etat_w3_q_net;
  w4_ancien <= etat_w4_q_net;
  w0_nouveau <= q_w0_dout_net;
  w1_nouveau <= q_w1_dout_net;
  w2_nouveau <= q_w2_dout_net;
  w3_nouveau <= q_w3_dout_net;
  w4_nouveau <= q_w4_dout_net;
  gw_x_net <= x0;
  retard_x1_q_net <= x1;
  retard_x2_q_net <= x2;
  retard_x3_q_net <= x3;
  retard_x4_q_net <= x4;
  mu_e_p_net <= mu_e;
  clk_net <= clk_2;
  ce_net <= ce_2;
  q_w0 : entity xil_defaultlib.dut_a1_xlconvert 
  generic map (
    bool_conversion => 0,
    din_arith => 2,
    din_bin_pt => 42,
    din_width => 49,
    dout_arith => 2,
    dout_bin_pt => 14,
    dout_width => 16,
    latency => 0,
    overflow => xlSaturate,
    quantization => xlRound
  )
  port map (
    clr => '0',
    en => "1",
    din => addition_w0_s_net,
    clk => clk_net,
    ce => ce_net,
    dout => q_w0_dout_net
  );
  q_w1 : entity xil_defaultlib.dut_a1_xlconvert 
  generic map (
    bool_conversion => 0,
    din_arith => 2,
    din_bin_pt => 42,
    din_width => 49,
    dout_arith => 2,
    dout_bin_pt => 14,
    dout_width => 16,
    latency => 0,
    overflow => xlSaturate,
    quantization => xlRound
  )
  port map (
    clr => '0',
    en => "1",
    din => addition_w1_s_net,
    clk => clk_net,
    ce => ce_net,
    dout => q_w1_dout_net
  );
  q_w2 : entity xil_defaultlib.dut_a1_xlconvert 
  generic map (
    bool_conversion => 0,
    din_arith => 2,
    din_bin_pt => 42,
    din_width => 49,
    dout_arith => 2,
    dout_bin_pt => 14,
    dout_width => 16,
    latency => 0,
    overflow => xlSaturate,
    quantization => xlRound
  )
  port map (
    clr => '0',
    en => "1",
    din => addition_w2_s_net,
    clk => clk_net,
    ce => ce_net,
    dout => q_w2_dout_net
  );
  q_w3 : entity xil_defaultlib.dut_a1_xlconvert 
  generic map (
    bool_conversion => 0,
    din_arith => 2,
    din_bin_pt => 42,
    din_width => 49,
    dout_arith => 2,
    dout_bin_pt => 14,
    dout_width => 16,
    latency => 0,
    overflow => xlSaturate,
    quantization => xlRound
  )
  port map (
    clr => '0',
    en => "1",
    din => addition_w3_s_net,
    clk => clk_net,
    ce => ce_net,
    dout => q_w3_dout_net
  );
  q_w4 : entity xil_defaultlib.dut_a1_xlconvert 
  generic map (
    bool_conversion => 0,
    din_arith => 2,
    din_bin_pt => 42,
    din_width => 49,
    dout_arith => 2,
    dout_bin_pt => 14,
    dout_width => 16,
    latency => 0,
    overflow => xlSaturate,
    quantization => xlRound
  )
  port map (
    clr => '0',
    en => "1",
    din => addition_w4_s_net,
    clk => clk_net,
    ce => ce_net,
    dout => q_w4_dout_net
  );
  addition_w0 : entity xil_defaultlib.sysgen_addsub_3a9c229a74 
  port map (
    clr => '0',
    a => correction0_p_net,
    b => etat_w0_q_net,
    clk => clk_net,
    ce => ce_net,
    s => addition_w0_s_net
  );
  addition_w1 : entity xil_defaultlib.sysgen_addsub_3a9c229a74 
  port map (
    clr => '0',
    a => correction1_p_net,
    b => etat_w1_q_net,
    clk => clk_net,
    ce => ce_net,
    s => addition_w1_s_net
  );
  addition_w2 : entity xil_defaultlib.sysgen_addsub_3a9c229a74 
  port map (
    clr => '0',
    a => correction2_p_net,
    b => etat_w2_q_net,
    clk => clk_net,
    ce => ce_net,
    s => addition_w2_s_net
  );
  addition_w3 : entity xil_defaultlib.sysgen_addsub_3a9c229a74 
  port map (
    clr => '0',
    a => correction3_p_net,
    b => etat_w3_q_net,
    clk => clk_net,
    ce => ce_net,
    s => addition_w3_s_net
  );
  addition_w4 : entity xil_defaultlib.sysgen_addsub_3a9c229a74 
  port map (
    clr => '0',
    a => correction4_p_net,
    b => etat_w4_q_net,
    clk => clk_net,
    ce => ce_net,
    s => addition_w4_s_net
  );
  correction0 : entity xil_defaultlib.dut_a1_xlmult 
  generic map (
    a_arith => xlSigned,
    a_bin_pt => 14,
    a_width => 16,
    b_arith => xlSigned,
    b_bin_pt => 28,
    b_width => 32,
    c_a_type => 0,
    c_a_width => 16,
    c_b_type => 0,
    c_b_width => 32,
    c_baat => 16,
    c_output_width => 48,
    c_type => 0,
    core_name0 => "dut_a1_mult_gen_v12_0_i1",
    extra_registers => 0,
    multsign => 2,
    overflow => 1,
    p_arith => xlSigned,
    p_bin_pt => 42,
    p_width => 48,
    quantization => 1
  )
  port map (
    clr => '0',
    core_clr => '1',
    en => "1",
    rst => "0",
    a => gw_x_net,
    b => mu_e_p_net,
    clk => clk_net,
    ce => ce_net,
    core_clk => clk_net,
    core_ce => ce_net,
    p => correction0_p_net
  );
  correction1 : entity xil_defaultlib.dut_a1_xlmult 
  generic map (
    a_arith => xlSigned,
    a_bin_pt => 14,
    a_width => 16,
    b_arith => xlSigned,
    b_bin_pt => 28,
    b_width => 32,
    c_a_type => 0,
    c_a_width => 16,
    c_b_type => 0,
    c_b_width => 32,
    c_baat => 16,
    c_output_width => 48,
    c_type => 0,
    core_name0 => "dut_a1_mult_gen_v12_0_i1",
    extra_registers => 0,
    multsign => 2,
    overflow => 1,
    p_arith => xlSigned,
    p_bin_pt => 42,
    p_width => 48,
    quantization => 1
  )
  port map (
    clr => '0',
    core_clr => '1',
    en => "1",
    rst => "0",
    a => retard_x1_q_net,
    b => mu_e_p_net,
    clk => clk_net,
    ce => ce_net,
    core_clk => clk_net,
    core_ce => ce_net,
    p => correction1_p_net
  );
  correction2 : entity xil_defaultlib.dut_a1_xlmult 
  generic map (
    a_arith => xlSigned,
    a_bin_pt => 14,
    a_width => 16,
    b_arith => xlSigned,
    b_bin_pt => 28,
    b_width => 32,
    c_a_type => 0,
    c_a_width => 16,
    c_b_type => 0,
    c_b_width => 32,
    c_baat => 16,
    c_output_width => 48,
    c_type => 0,
    core_name0 => "dut_a1_mult_gen_v12_0_i1",
    extra_registers => 0,
    multsign => 2,
    overflow => 1,
    p_arith => xlSigned,
    p_bin_pt => 42,
    p_width => 48,
    quantization => 1
  )
  port map (
    clr => '0',
    core_clr => '1',
    en => "1",
    rst => "0",
    a => retard_x2_q_net,
    b => mu_e_p_net,
    clk => clk_net,
    ce => ce_net,
    core_clk => clk_net,
    core_ce => ce_net,
    p => correction2_p_net
  );
  correction3 : entity xil_defaultlib.dut_a1_xlmult 
  generic map (
    a_arith => xlSigned,
    a_bin_pt => 14,
    a_width => 16,
    b_arith => xlSigned,
    b_bin_pt => 28,
    b_width => 32,
    c_a_type => 0,
    c_a_width => 16,
    c_b_type => 0,
    c_b_width => 32,
    c_baat => 16,
    c_output_width => 48,
    c_type => 0,
    core_name0 => "dut_a1_mult_gen_v12_0_i1",
    extra_registers => 0,
    multsign => 2,
    overflow => 1,
    p_arith => xlSigned,
    p_bin_pt => 42,
    p_width => 48,
    quantization => 1
  )
  port map (
    clr => '0',
    core_clr => '1',
    en => "1",
    rst => "0",
    a => retard_x3_q_net,
    b => mu_e_p_net,
    clk => clk_net,
    ce => ce_net,
    core_clk => clk_net,
    core_ce => ce_net,
    p => correction3_p_net
  );
  correction4 : entity xil_defaultlib.dut_a1_xlmult 
  generic map (
    a_arith => xlSigned,
    a_bin_pt => 14,
    a_width => 16,
    b_arith => xlSigned,
    b_bin_pt => 28,
    b_width => 32,
    c_a_type => 0,
    c_a_width => 16,
    c_b_type => 0,
    c_b_width => 32,
    c_baat => 16,
    c_output_width => 48,
    c_type => 0,
    core_name0 => "dut_a1_mult_gen_v12_0_i1",
    extra_registers => 0,
    multsign => 2,
    overflow => 1,
    p_arith => xlSigned,
    p_bin_pt => 42,
    p_width => 48,
    quantization => 1
  )
  port map (
    clr => '0',
    core_clr => '1',
    en => "1",
    rst => "0",
    a => retard_x4_q_net,
    b => mu_e_p_net,
    clk => clk_net,
    ce => ce_net,
    core_clk => clk_net,
    core_ce => ce_net,
    p => correction4_p_net
  );
  etat_w0 : entity xil_defaultlib.dut_a1_xldelay 
  generic map (
    latency => 1,
    reg_retiming => 0,
    reset => 0,
    width => 16
  )
  port map (
    en => '1',
    rst => '0',
    d => q_w0_dout_net,
    clk => clk_net,
    ce => ce_net,
    q => etat_w0_q_net
  );
  etat_w1 : entity xil_defaultlib.dut_a1_xldelay 
  generic map (
    latency => 1,
    reg_retiming => 0,
    reset => 0,
    width => 16
  )
  port map (
    en => '1',
    rst => '0',
    d => q_w1_dout_net,
    clk => clk_net,
    ce => ce_net,
    q => etat_w1_q_net
  );
  etat_w2 : entity xil_defaultlib.dut_a1_xldelay 
  generic map (
    latency => 1,
    reg_retiming => 0,
    reset => 0,
    width => 16
  )
  port map (
    en => '1',
    rst => '0',
    d => q_w2_dout_net,
    clk => clk_net,
    ce => ce_net,
    q => etat_w2_q_net
  );
  etat_w3 : entity xil_defaultlib.dut_a1_xldelay 
  generic map (
    latency => 1,
    reg_retiming => 0,
    reset => 0,
    width => 16
  )
  port map (
    en => '1',
    rst => '0',
    d => q_w3_dout_net,
    clk => clk_net,
    ce => ce_net,
    q => etat_w3_q_net
  );
  etat_w4 : entity xil_defaultlib.dut_a1_xldelay 
  generic map (
    latency => 1,
    reg_retiming => 0,
    reset => 0,
    width => 16
  )
  port map (
    en => '1',
    rst => '0',
    d => q_w4_dout_net,
    clk => clk_net,
    ce => ce_net,
    q => etat_w4_q_net
  );
end structural;
-- Generated from Simulink block A1_LMS/DUT_A1_struct
library IEEE;
use IEEE.std_logic_1164.all;
library xil_defaultlib;
use xil_defaultlib.conv_pkg.all;
entity dut_a1_struct is
  port (
    gw_d : in std_logic_vector( 16-1 downto 0 );
    gw_x : in std_logic_vector( 16-1 downto 0 );
    clk_2 : in std_logic;
    ce_2 : in std_logic;
    gw_out_e : out std_logic_vector( 16-1 downto 0 );
    gw_out_w0 : out std_logic_vector( 16-1 downto 0 );
    gw_out_w1 : out std_logic_vector( 16-1 downto 0 );
    gw_out_w2 : out std_logic_vector( 16-1 downto 0 );
    gw_out_w3 : out std_logic_vector( 16-1 downto 0 );
    gw_out_w4 : out std_logic_vector( 16-1 downto 0 );
    gw_out_y : out std_logic_vector( 36-1 downto 0 )
  );
end dut_a1_struct;
architecture structural of dut_a1_struct is 
  signal clk_net : std_logic;
  signal retard_x3_q_net : std_logic_vector( 16-1 downto 0 );
  signal gw_x_net : std_logic_vector( 16-1 downto 0 );
  signal etat_w3_q_net : std_logic_vector( 16-1 downto 0 );
  signal retard_x4_q_net : std_logic_vector( 16-1 downto 0 );
  signal etat_w0_q_net : std_logic_vector( 16-1 downto 0 );
  signal soustraction_d_y_s_net : std_logic_vector( 17-1 downto 0 );
  signal q_w1_dout_net : std_logic_vector( 16-1 downto 0 );
  signal retard_x1_q_net : std_logic_vector( 16-1 downto 0 );
  signal ce_net : std_logic;
  signal q_w2_dout_net : std_logic_vector( 16-1 downto 0 );
  signal gw_d_net : std_logic_vector( 16-1 downto 0 );
  signal etat_w1_q_net : std_logic_vector( 16-1 downto 0 );
  signal q_y_dout_net : std_logic_vector( 16-1 downto 0 );
  signal etat_w4_q_net : std_logic_vector( 16-1 downto 0 );
  signal etat_w2_q_net : std_logic_vector( 16-1 downto 0 );
  signal mu_op_net : std_logic_vector( 16-1 downto 0 );
  signal retard_x2_q_net : std_logic_vector( 16-1 downto 0 );
  signal q_e_dout_net : std_logic_vector( 16-1 downto 0 );
  signal mu_e_p_net : std_logic_vector( 32-1 downto 0 );
  signal q_w3_dout_net : std_logic_vector( 16-1 downto 0 );
  signal q_w4_dout_net : std_logic_vector( 16-1 downto 0 );
  signal q_w0_dout_net : std_logic_vector( 16-1 downto 0 );
  signal somme4_s_net : std_logic_vector( 36-1 downto 0 );
begin
  gw_d_net <= gw_d;
  gw_out_e <= q_e_dout_net;
  gw_out_w0 <= q_w0_dout_net;
  gw_out_w1 <= q_w1_dout_net;
  gw_out_w2 <= q_w2_dout_net;
  gw_out_w3 <= q_w3_dout_net;
  gw_out_w4 <= q_w4_dout_net;
  gw_out_y <= somme4_s_net;
  gw_x_net <= gw_x;
  clk_net <= clk_2;
  ce_net <= ce_2;
  fir : entity xil_defaultlib.dut_a1_fir 
  port map (
    x0 => gw_x_net,
    x1 => retard_x1_q_net,
    x2 => retard_x2_q_net,
    x3 => retard_x3_q_net,
    x4 => retard_x4_q_net,
    w0 => etat_w0_q_net,
    w1 => etat_w1_q_net,
    w2 => etat_w2_q_net,
    w3 => etat_w3_q_net,
    w4 => etat_w4_q_net,
    clk_2 => clk_net,
    ce_2 => ce_net,
    y => somme4_s_net
  );
  mise_a_jour_lms : entity xil_defaultlib.dut_a1_mise_a_jour_lms 
  port map (
    x0 => gw_x_net,
    x1 => retard_x1_q_net,
    x2 => retard_x2_q_net,
    x3 => retard_x3_q_net,
    x4 => retard_x4_q_net,
    mu_e => mu_e_p_net,
    clk_2 => clk_net,
    ce_2 => ce_net,
    w0_ancien => etat_w0_q_net,
    w1_ancien => etat_w1_q_net,
    w2_ancien => etat_w2_q_net,
    w3_ancien => etat_w3_q_net,
    w4_ancien => etat_w4_q_net,
    w0_nouveau => q_w0_dout_net,
    w1_nouveau => q_w1_dout_net,
    w2_nouveau => q_w2_dout_net,
    w3_nouveau => q_w3_dout_net,
    w4_nouveau => q_w4_dout_net
  );
  q_e : entity xil_defaultlib.dut_a1_xlconvert 
  generic map (
    bool_conversion => 0,
    din_arith => 2,
    din_bin_pt => 14,
    din_width => 17,
    dout_arith => 2,
    dout_bin_pt => 14,
    dout_width => 16,
    latency => 0,
    overflow => xlSaturate,
    quantization => xlRound
  )
  port map (
    clr => '0',
    en => "1",
    din => soustraction_d_y_s_net,
    clk => clk_net,
    ce => ce_net,
    dout => q_e_dout_net
  );
  q_y : entity xil_defaultlib.dut_a1_xlconvert 
  generic map (
    bool_conversion => 0,
    din_arith => 2,
    din_bin_pt => 28,
    din_width => 36,
    dout_arith => 2,
    dout_bin_pt => 14,
    dout_width => 16,
    latency => 0,
    overflow => xlSaturate,
    quantization => xlRound
  )
  port map (
    clr => '0',
    en => "1",
    din => somme4_s_net,
    clk => clk_net,
    ce => ce_net,
    dout => q_y_dout_net
  );
  mu : entity xil_defaultlib.sysgen_constant_c60a8b77d5 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    op => mu_op_net
  );
  mu_e : entity xil_defaultlib.dut_a1_xlmult 
  generic map (
    a_arith => xlSigned,
    a_bin_pt => 14,
    a_width => 16,
    b_arith => xlSigned,
    b_bin_pt => 14,
    b_width => 16,
    c_a_type => 0,
    c_a_width => 16,
    c_b_type => 0,
    c_b_width => 16,
    c_baat => 16,
    c_output_width => 32,
    c_type => 0,
    core_name0 => "dut_a1_mult_gen_v12_0_i0",
    extra_registers => 0,
    multsign => 2,
    overflow => 1,
    p_arith => xlSigned,
    p_bin_pt => 28,
    p_width => 32,
    quantization => 1
  )
  port map (
    clr => '0',
    core_clr => '1',
    en => "1",
    rst => "0",
    a => mu_op_net,
    b => q_e_dout_net,
    clk => clk_net,
    ce => ce_net,
    core_clk => clk_net,
    core_ce => ce_net,
    p => mu_e_p_net
  );
  retard_x1 : entity xil_defaultlib.dut_a1_xldelay 
  generic map (
    latency => 1,
    reg_retiming => 0,
    reset => 0,
    width => 16
  )
  port map (
    en => '1',
    rst => '0',
    d => gw_x_net,
    clk => clk_net,
    ce => ce_net,
    q => retard_x1_q_net
  );
  retard_x2 : entity xil_defaultlib.dut_a1_xldelay 
  generic map (
    latency => 1,
    reg_retiming => 0,
    reset => 0,
    width => 16
  )
  port map (
    en => '1',
    rst => '0',
    d => retard_x1_q_net,
    clk => clk_net,
    ce => ce_net,
    q => retard_x2_q_net
  );
  retard_x3 : entity xil_defaultlib.dut_a1_xldelay 
  generic map (
    latency => 1,
    reg_retiming => 0,
    reset => 0,
    width => 16
  )
  port map (
    en => '1',
    rst => '0',
    d => retard_x2_q_net,
    clk => clk_net,
    ce => ce_net,
    q => retard_x3_q_net
  );
  retard_x4 : entity xil_defaultlib.dut_a1_xldelay 
  generic map (
    latency => 1,
    reg_retiming => 0,
    reset => 0,
    width => 16
  )
  port map (
    en => '1',
    rst => '0',
    d => retard_x3_q_net,
    clk => clk_net,
    ce => ce_net,
    q => retard_x4_q_net
  );
  soustraction_d_y : entity xil_defaultlib.sysgen_addsub_7eb09de310 
  port map (
    clr => '0',
    a => gw_d_net,
    b => q_y_dout_net,
    clk => clk_net,
    ce => ce_net,
    s => soustraction_d_y_s_net
  );
end structural;
-- Generated from Simulink block 
library IEEE;
use IEEE.std_logic_1164.all;
library xil_defaultlib;
use xil_defaultlib.conv_pkg.all;
entity dut_a1_default_clock_driver is
  port (
    dut_a1_sysclk : in std_logic;
    dut_a1_sysce : in std_logic;
    dut_a1_sysclr : in std_logic;
    dut_a1_clk2 : out std_logic;
    dut_a1_ce2 : out std_logic
  );
end dut_a1_default_clock_driver;
architecture structural of dut_a1_default_clock_driver is 
begin
  clockdriver : entity xil_defaultlib.xlclockdriver 
  generic map (
    period => 2,
    log_2_period => 2
  )
  port map (
    sysclk => dut_a1_sysclk,
    sysce => dut_a1_sysce,
    sysclr => dut_a1_sysclr,
    clk => dut_a1_clk2,
    ce => dut_a1_ce2
  );
end structural;
-- Generated from Simulink block 
library IEEE;
use IEEE.std_logic_1164.all;
library xil_defaultlib;
use xil_defaultlib.conv_pkg.all;
entity dut_a1 is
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
end dut_a1;
architecture structural of dut_a1 is 
  attribute core_generation_info : string;
  attribute core_generation_info of structural : architecture is "dut_a1,sysgen_core_2022_2,{,compilation=IP Catalog,block_icon_display=Default,family=kintex7,part=xc7k160t,speed=-3,package=fbg676,synthesis_language=vhdl,hdl_library=xil_defaultlib,synthesis_strategy=Vivado Synthesis Defaults,implementation_strategy=Vivado Implementation Defaults,testbench=0,interface_doc=0,ce_clr=0,clock_period=25,system_simulink_period=2.5e-08,waveform_viewer=0,axilite_interface=0,ip_catalog_plugin=0,hwcosim_burst_mode=0,simulation_time=9.995e-05,addsub=10,constant=1,convert=7,delay=9,mult=11,}";
  signal ce_2_net : std_logic;
  signal clk_2_net : std_logic;
begin
  dut_a1_default_clock_driver : entity xil_defaultlib.dut_a1_default_clock_driver 
  port map (
    dut_a1_sysclk => clk,
    dut_a1_sysce => '1',
    dut_a1_sysclr => '0',
    dut_a1_clk2 => clk_2_net,
    dut_a1_ce2 => ce_2_net
  );
  dut_a1_struct : entity xil_defaultlib.dut_a1_struct 
  port map (
    gw_d => gw_d,
    gw_x => gw_x,
    clk_2 => clk_2_net,
    ce_2 => ce_2_net,
    gw_out_e => gw_out_e,
    gw_out_w0 => gw_out_w0,
    gw_out_w1 => gw_out_w1,
    gw_out_w2 => gw_out_w2,
    gw_out_w3 => gw_out_w3,
    gw_out_w4 => gw_out_w4,
    gw_out_y => gw_out_y
  );
end structural;
