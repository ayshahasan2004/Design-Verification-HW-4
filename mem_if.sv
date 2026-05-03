// mem_if.sv
interface mem_if(input logic clk);
  logic        read;
  logic        write;
  logic [15:0] addr;
  logic [7:0]  data_in;
  logic [8:0]  data_out;

  // Checker: prevent simultaneous read and write
  always @(posedge clk) begin
    if (read && write)
      $error("Checker: read and write both asserted at time %t", $time);
  end

  // Clocking block for testbench (posedge clk = 10MHz)
  clocking cb @(posedge clk);
    default input #1step output #0;
    output read, write, addr, data_in;
    input  data_out;
  endclocking

  // Modport for DUT (no clocking block)
  modport dut (
    input  clk, read, write, addr, data_in,
    output data_out
  );

  // Modport for testbench: clocking block + read as input for monitoring
  modport tb (
    clocking cb,
    input read
  );

endinterface
