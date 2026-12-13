`timescale 1ns/1ps
module a1_netlist_tb;
  reg clk=0, reset=1, ce=0;
  reg signed [15:0] x=0,d=0;
  wire signed [35:0] y;
  wire signed [15:0] e,w0_next,w1_next,w2_next,w3_next,w4_next;
  a1_lms_netlist dut(.*);
  always #12.5 clk=~clk;
  integer f,rc,count=0,errors=0;
  integer xi,di,yhi,ylo,ei,w0,w1,w2,w3,w4;
  reg signed [63:0] expected_y;
  initial begin
    f=$fopen("vectors.txt","r");if(!f)$fatal(1,"vectors missing");
    #200;@(posedge clk);#1;reset=0;
    while(!$feof(f))begin
      rc=$fscanf(f,"%d %d %d %d %d %d %d %d %d %d\n",xi,di,yhi,ylo,ei,w0,w1,w2,w3,w4);
      if(rc!=10)$fatal(1,"malformed vector");
      @(negedge clk);x=xi;d=di;ce=1;
      expected_y=yhi;expected_y=(expected_y<<<16)+ylo;
      #5;
      if(y!==expected_y[35:0] || e!==ei[15:0] || w0_next!==w0[15:0] ||
         w1_next!==w1[15:0] || w2_next!==w2[15:0] ||
         w3_next!==w3[15:0] || w4_next!==w4[15:0])begin
        errors++;if(errors<5)$display("DIFFERENCE sample=%0d y=%h expected=%h",count,y,expected_y[35:0]);
      end
      count++;
      @(posedge clk);#1;ce=0;@(posedge clk);#1;
    end
    $fclose(f);
    $display("A1_NETLIST_CHECK samples=%0d errors=%0d",count,errors);
    if(count!=2000 || errors!=0)$fatal(1,"A1 netlist mismatch");
    $display("A1_NETLIST_PASS_DEMO_NOT_OFFICIAL");$finish;
  end
endmodule
