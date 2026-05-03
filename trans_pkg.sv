// trans_pkg.sv
package trans_pkg;

  class Transaction;
    rand bit [15:0] address;
    rand bit [7:0]  data_in;
    bit [8:0]       data_out;
    bit [8:0]       expected_data;
    static int      error = 0;

    // Custom constructor: randomizes address and data_in
    function new();
      void'(randomize());
    endfunction

    // Print data_out with time
    function void print_data_out();
      $display("[Time=%0t] data_out = %h", $time, data_out);
    endfunction

    // Static function to print error count
    static function void print_error();
      $display("[Time=%0t] Total Errors = %0d", $time, error);
    endfunction

    // Check expected vs actual and increment error if mismatch
    function void check_data(bit [8:0] actual);
      if (expected_data !== actual) begin
        error++;
        $error("[Checker] MISMATCH at Time=%0t: expected=%h, actual=%h", $time, expected_data, actual);
      end else begin
        $display("[Checker] MATCH at Time=%0t: expected=%h, actual=%h", $time, expected_data, actual);
      end
    endfunction

    // Deep copy function
    function Transaction copy();
      Transaction t = new();
      t.address       = this.address;
      t.data_in       = this.data_in;
      t.data_out      = this.data_out;
      t.expected_data = this.expected_data;
      return t;
    endfunction

  endclass

endpackage
