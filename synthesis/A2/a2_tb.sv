`timescale 1ns/1ps
module a2_tb;
  reg clk=0, reset=1, ce=0;
  reg signed [15:0] x=0, d=0;
  wire signed [35:0] y;
  wire signed [15:0] e, w0, w1, w2, w3, w4;
  integer fd, csv, fields, n, errors=0;
  integer X, D, E, W0, W1, W2, W3, W4;
  reg signed [63:0] Y;
  always #12.5 clk=~clk;
`ifdef NETLIST
  a2_rla_netlist dut(clk,reset,ce,x,d,y,e,w0,w1,w2,w3,w4);
`else
  a2_rla dut(clk,reset,ce,x,d,y,e,w0,w1,w2,w3,w4);
`endif

  initial begin
    fd=$fopen("vectors_XSIM.txt","r");
    csv=$fopen("A2_RTL_observations.csv","w");
    if (!fd || !csv) $fatal(1,"File open failed");
    $fdisplay(csv,"row,y_int,e_int,w0_int,w1_int,w2_int,w3_int,w4_int");
    repeat (10) @(posedge clk);
    for (n=0;n<2080;n=n+1) begin
      if (n==0 || n==2000 || n==2016) begin
        @(negedge clk); reset=1; ce=0;
        @(posedge clk);
      end
      @(negedge clk);
      fields=$fscanf(fd,"%d %d %d %d %d %d %d %d %d\n",X,D,Y,E,W0,W1,W2,W3,W4);
      if (fields!=9) $fatal(1,"Incomplete vector on row %0d",n);
      reset=0; ce=1; x=X; d=D;
      @(posedge clk);
      $fdisplay(csv,"%0d,%0d,%0d,%0d,%0d,%0d,%0d,%0d",n,y,e,w0,w1,w2,w3,w4);
      if ($signed(y)!==Y || $signed(e)!==E || $signed(w0)!==W0 ||
          $signed(w1)!==W1 || $signed(w2)!==W2 || $signed(w3)!==W3 ||
          $signed(w4)!==W4) begin
        if (errors<8) $display("Mismatch row %0d: y=%0d expected %0d",n,y,Y);
        errors=errors+1;
      end
      @(negedge clk); ce=0;
      @(posedge clk);
    end
    $fclose(fd); $fclose(csv);
    if (errors) $fatal(1,"A2: %0d mismatches in %0d vectors",errors,n);
    $display("A2 PASS: 2000 common + 16 impulse + 64 limit vectors, zero mismatches");
    $finish;
  end
endmodule
