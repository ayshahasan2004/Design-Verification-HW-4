// my_mem.sv
module my_mem (mem_if.dut mif);

  logic [8:0] mem [0:65535];
  logic       parity;

  always @(posedge mif.clk) begin
    if (mif.write) begin
      parity = ^mif.data_in;
      mem[mif.addr] = {parity, mif.data_in};
    end
    if (mif.read) begin
      mif.data_out <= mem[mif.addr];
    end
  end

endmodule
