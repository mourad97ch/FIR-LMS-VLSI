`timescale 1ns/1ps
module A0_netlist_tb;
 reg clk=0;
 reg [15:0] x=0;
 wire [35:0] y;
 reg [15:0] inputs[0:2063];
 reg [35:0] expected[0:2063];
 integer n, errors=0, fd;
 A0_corrected dut(.clk(clk),.gateway_in_fix16_14(x),.gateway_out(y));
 always #12.5 clk=~clk;
 initial begin
  $readmemh("input.hex",inputs);
  $readmemh("expected.hex",expected);
  fd=$fopen("A0_netlist_results.csv","w");
  $fwrite(fd,"n,input_word,expected_word,actual_word,equal\n");
  // Leave Xilinx GSR startup and feed zero history before the first sample.
  #200;
  for(n=0;n<2064;n=n+1) begin
   @(negedge clk);
   while(dut.U0.fir_5_taps_default_clock_driver_n_0 !== 1'b1) @(negedge clk);
   // Observe the combinational output before the enabled sampling edge:
   // x[n] is current, while the four delay registers contain x[n-1..n-4].
   x=inputs[n];
   #1;
   $fwrite(fd,"%0d,%04h,%09h,%09h,%0d\n",n,x,expected[n],y,(y===expected[n]));
   if(y !== expected[n]) begin
    errors=errors+1;
    if(errors<=10) $display("MISMATCH n=%0d expected=%h actual=%h",n,expected[n],y);
   end
  end
  $fclose(fd);
  $display("A0_NETLIST_CHECK samples=2064 official=2000 boundaries=64 errors=%0d",errors);
  if(errors) $fatal(1,"A0 netlist does not match the independent integer FIR reference");
  $display("A0_NETLIST_VALIDATION_PASS");
  $finish;
 end
 initial begin #200000; $fatal(1,"Clock-enable timeout"); end
endmodule
