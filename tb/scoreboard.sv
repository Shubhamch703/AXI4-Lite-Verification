class scoreboard;

  mailbox #(transaction) scb_mbx;
  bit [31:0] ref_mem[0:15];
  int unsigned write_index;
  int unsigned read_index;
  bit [31:0] expected_data;
  int pass_count;
  int fail_count;
  int total_count;


  // Initialize Memory Registers and Counters
  task initialize();

    for (int i = 0; i<16; i++)
      ref_mem[i] = 32'h00000000;

    pass_count = 0;
    fail_count = 0;
    total_count = 0;

  endtask


  // Check Address Validity
  function bit valid_address(bit [31:0] addr);

    return ((addr <= 32'h0000003C) && (addr[1:0] == 2'b00));

  endfunction


  // Update Reference Memory
  task update_memory(transaction item);

    if (valid_address(item.AWADDR)) begin

      write_index = (item.AWADDR)/4;

      for (int i = 0; i<4; i++) begin

        if (item.WSTRB[i])
          ref_mem[write_index][8*i +: 8] = item.WDATA[8*i +: 8];

      end

      $display("T=%0t [Scoreboard] Memory Updated: ADDR=%h DATA=%h",
               $time, item.AWADDR, ref_mem[write_index]);

    end

  endtask


  // Check Read Data
  function bit check_read(transaction item);

    if (!valid_address(item.ARADDR)) begin

      $display("T=%0t [Scoreboard] Read Data Check Skipped: Invalid Address",
               $time);

      return 1;

    end

    read_index = item.ARADDR/4;
    expected_data = ref_mem[read_index];

    if (expected_data === item.RDATA) begin

      $display("T=%0t [Scoreboard] PASS: Read Data Matches",$time);

      $display("ADDR=%h EXPECTED=%h ACTUAL=%h",
               item.ARADDR, expected_data, item.RDATA);

      return 1;

    end

    else begin

      $display("T=%0t [Scoreboard] FAIL: Read Data Mismatch",$time);

      $display("ADDR=%h EXPECTED=%h ACTUAL=%h",
               item.ARADDR, expected_data, item.RDATA);

      return 0;

    end

  endfunction


  // Check Write and Read Responses
  function bit check_response(transaction item);

    bit [1:0] expected_bresp;
    bit [1:0] expected_rresp;

    bit bresp_pass;
    bit rresp_pass;


    //Expected Write Response
    if (valid_address(item.AWADDR))
      expected_bresp = 2'b00;

    else
      expected_bresp = 2'b11;


    //Expected Read Response
    if (valid_address(item.ARADDR))
      expected_rresp = 2'b00;

    else
      expected_rresp = 2'b11;


    // Check Write Response
    if (item.BRESP === expected_bresp) begin

      $display("T=%0t [Scoreboard] PASS: Write Response",$time);

      bresp_pass = 1;

    end

    else begin

      $display("T=%0t [Scoreboard] FAIL: Write Response",$time);

      $display("AWADDR=%h EXPECTED=%02b ACTUAL=%02b",
               item.AWADDR, expected_bresp, item.BRESP);

      bresp_pass = 0;

    end


    // Check Read Response
    if (item.RRESP === expected_rresp) begin

      $display("T=%0t [Scoreboard] PASS: Read Response",$time);

      rresp_pass = 1;

    end

    else begin

      $display("T=%0t [Scoreboard] FAIL: Read Response",$time);

      $display("ARADDR=%h EXPECTED=%02b ACTUAL=%02b",
               item.ARADDR, expected_rresp, item.RRESP);

      rresp_pass = 0;

    end

    return (bresp_pass && rresp_pass);

  endfunction


  //Scoreboard Report
  task report();

    $display("------------SCOREBOARD REPORT------------");
    $display("Total Transactions -> %0d", total_count);
    $display("Total Passes -> %0d", pass_count);
    $display("Total Fails -> %0d", fail_count);

    if ((fail_count == 0) && (total_count > 0))
      $display("RESULT: ALL TRANSACTIONS PASSED");

    else if (total_count == 0)
      $display("RESULT: NO TRANSACTIONS CHECKED");

    else
      $display("RESULT: VERIFICATION FAILED");

    $display("-----------------------------------------");

  endtask


  // Run Scoreboard
  task run();

    $display("T=%0t [Scoreboard] Starting ...", $time);

    initialize();

    forever begin

      transaction item;

      bit read_pass;
      bit response_pass;

      scb_mbx.get(item);

      $display("T=%0t [Scoreboard] Checking Transaction %0d",
               $time, total_count + 1);


      update_memory(item);

      read_pass = check_read(item);

      response_pass = check_response(item);

      if (read_pass && response_pass) begin

        pass_count++;
        $display("[Scoreboard] TRANSACTION PASSED");

      end

      else begin

        fail_count++;
        $display("[Scoreboard] TRANSACTION FAILED");

      end

      total_count++;

    end

  endtask

endclass