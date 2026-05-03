// top.sv
module top;

  logic clk;

  // 10 MHz clock: period = 100ns => half-period = 50ns
  initial begin
    clk = 0;
    forever #50 clk = ~clk;
  end

  // Instantiate interface
  mem_if intf(.clk(clk));

  // Instantiate DUT using dut modport
  my_mem dut(.mif(intf.dut));

  // Instantiate testbench program using tb modport
  testbench tb(.tif(intf.tb));

  // Waveform dump (VPD format for DVE)
  initial begin
    $vcdplusfile("waves.vpd");
    $vcdpluson(0, top);
    #5000000;
    $display("Timeout reached");
    $finish;
  end

endmodule
