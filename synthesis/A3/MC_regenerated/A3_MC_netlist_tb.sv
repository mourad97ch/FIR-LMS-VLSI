`timescale 1ns/1ps
module A3_MC_netlist_tb;
  reg clk=0;
  reg [15:0] x=0,d=0;
  wire [35:0] y;
  wire [15:0] e,w0n,w1n,w2n,w3n,w4n;
  A3_MC_netlist dut(.clk(clk),.gw_x(x),.gw_d(d),.gw_out_y(y),
    .gw_out_e(e),.gw_out_w0(w0n),.gw_out_w1(w1n),.gw_out_w2(w2n),
    .gw_out_w3(w3n),.gw_out_w4(w4n));
  always #12.5 clk=~clk;
  integer f,fd,rc,count=0,errors=0;
  integer xi,di,yhi,ylo,ei,w0,w1,w2,w3,w4;
  reg signed [63:0] expected_y;
  initial begin
    f=$fopen("vectors.txt","r");if(!f)$fatal(1,"vectors missing");
    fd=$fopen("A3_MC_netlist_results.csv","w");
    $fwrite(fd,"n,y_word,e_word,w0_word,w1_word,w2_word,w3_word,w4_word,equal\n");
    #200;
    while(!$feof(f))begin
      rc=$fscanf(f,"%d %d %d %d %d %d %d %d %d %d\n",xi,di,yhi,ylo,ei,w0,w1,w2,w3,w4);
      if(rc!=10)$fatal(1,"malformed vector");
      @(negedge clk);
      while(dut.U0.a3_rla_dut_default_clock_driver_n_0 !== 1'b1) @(negedge clk);
      x=xi;d=di;expected_y=yhi;expected_y=(expected_y<<<16)+ylo;
      #5;
      if(y!==expected_y[35:0] || e!==ei[15:0] || w0n!==w0[15:0] ||
         w1n!==w1[15:0] || w2n!==w2[15:0] || w3n!==w3[15:0] || w4n!==w4[15:0])begin
        errors++;if(errors<=5)$display("MC_MISMATCH sample=%0d y=%h expected=%h",count,y,expected_y[35:0]);
        if(count>0) $fwrite(fd,"%0d,%h,%h,%h,%h,%h,%h,%h,0\n",count-1,y,e,w0n,w1n,w2n,w3n,w4n);
      end else if(count>0) $fwrite(fd,"%0d,%h,%h,%h,%h,%h,%h,%h,1\n",count-1,y,e,w0n,w1n,w2n,w3n,w4n);
      count++;
    end
    $fclose(f);$fclose(fd);
    $display("A3_MC_NETLIST_CHECK samples=%0d raw=%0d errors=%0d",count-1,count,errors);
    if(count!=2001 || errors!=0)$fatal(1,"MC netlist mismatch");
    $display("A3_MC_NETLIST_PASS_REFERENCE");$finish;
  end
  initial begin #200000;$fatal(1,"MC clock-enable timeout");end
endmodule
