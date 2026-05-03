// testbench.sv
program automatic testbench(mem_if.tb tif);
  import trans_pkg::*;

  // Queues
  Transaction gen_q[$];
  Transaction drv_q[$];
  Transaction monitor_q[$];
  Transaction expected_q[$];

  int num_transactions = 10;
  int driven_count     = 0;
  int checked_count    = 0;

  //------------------------------------------------------------
  // Generator
  //------------------------------------------------------------
  task generator(int num_trans);
    Transaction t;
    for (int i = 0; i < num_trans; i++) begin
      t = new();
      gen_q.push_back(t);
      $display("[Generator] [%0d] addr=%h  data_in=%h", i, t.address, t.data_in);
    end
  endtask

  //------------------------------------------------------------
  // Driver
  //------------------------------------------------------------
  task driver();
    Transaction t;
    tif.cb.write   <= 0;
    tif.cb.read    <= 0;
    tif.cb.addr    <= 0;
    tif.cb.data_in <= 0;
    @(tif.cb);

    forever begin
      if (drv_q.size() > 0) begin
        t = drv_q.pop_front();

        // WRITE phase
        @(tif.cb);
        tif.cb.write   <= 1;
        tif.cb.read    <= 0;
        tif.cb.addr    <= t.address;
        tif.cb.data_in <= t.data_in;
        $display("[Driver] WRITE addr=%h data_in=%h", t.address, t.data_in);

        @(tif.cb);
        tif.cb.write <= 0;

        // Compute expected (parity + data)
        t.expected_data = {^t.data_in, t.data_in};
        expected_q.push_back(t.copy());

        // READ phase
        @(tif.cb);
        tif.cb.read <= 1;
        tif.cb.addr <= t.address;
        $display("[Driver] READ  addr=%h", t.address);

        @(tif.cb);
        tif.cb.read <= 0;

        driven_count++;
      end else begin
        @(tif.cb);
      end
    end
  endtask

  //------------------------------------------------------------
  // Monitor: observe data_out via clocking block input
  // Use interface signal directly to detect read (it's a TB output)
  //------------------------------------------------------------
  task monitor();
    Transaction t;
    forever begin
      @(tif.cb);
      // tif.cb.read is an OUTPUT from TB side, so read it directly from interface
      if (tif.read === 1) begin
        // data_out is registered, valid next cycle
        @(tif.cb);
        t = new();
        t.data_out = tif.cb.data_out;
        monitor_q.push_back(t);
        $display("[Monitor] Captured data_out=%h", t.data_out);
      end
    end
  endtask

  //------------------------------------------------------------
  // Checker
  //------------------------------------------------------------
  task checker();
    Transaction actual;
    Transaction exp;
    forever begin
      wait(monitor_q.size() > 0 && expected_q.size() > 0);
      actual = monitor_q.pop_front();
      exp    = expected_q.pop_front();
      exp.check_data(actual.data_out);
      Transaction::print_error();
      checked_count++;
    end
  endtask

  //------------------------------------------------------------
  // Main
  //------------------------------------------------------------
  initial begin
    $display("=== Testbench Start ===");
    generator(num_transactions);
    drv_q = gen_q;

    fork
      driver();
      monitor();
      checker();
    join_none

    wait(checked_count == num_transactions);
    $display("=== All %0d transactions checked ===", num_transactions);
    Transaction::print_error();
    $finish;
  end

endprogram
