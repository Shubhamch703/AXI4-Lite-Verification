class generator;

  mailbox #(transaction) drv_mbx;
  event drv_done;

  int num = 20;
  int mem_reg_count = 16;
  int invalid_count = 5;

  //Initialize DUT Memory
  task initialize_memory();

    for (int i = 0; i < mem_reg_count; i++) begin

      transaction item = new();

      item.AWADDR = i*4;
      item.ARADDR = i*4;
      item.WDATA = 32'h00000000;
      item.WSTRB = 4'b1111;
      item.AWPROT = 3'b000;
      item.ARPROT = 3'b000;
      item.BREADY = 1'b1;
      item.RREADY = 1'b1;

      drv_mbx.put(item);
      @(drv_done);

    end

    $display("[Generator] Memory initialization completed");

  endtask
  
  
  //Directed Tests
  task invalid_address_test();

    transaction item;

    // Test 1: Establish known contents at register zero
    item = new();

    item.AWADDR = 32'h00000000;
    item.ARADDR = 32'h00000000;
    item.WDATA  = 32'hAABBCCDD;
    item.WSTRB  = 4'b1111;
    item.AWPROT = 3'b000;
    item.ARPROT = 3'b000;
    item.BREADY = 1'b1;
    item.RREADY = 1'b1;

    drv_mbx.put(item);
    @(drv_done);


    // Test 2: Invalid Write, Valid Read
    item = new();

    item.AWADDR = 32'h00000040;
    item.ARADDR = 32'h00000000;
    item.WDATA  = 32'hFFFFFFFF;
    item.WSTRB  = 4'b1111;
    item.AWPROT = 3'b000;
    item.ARPROT = 3'b000;
    item.BREADY = 1'b1;
    item.RREADY = 1'b1;

    drv_mbx.put(item);
    @(drv_done);


    // Test 3: Valid Write, Invalid Read
    item = new();

    item.AWADDR = 32'h00000004;
    item.ARADDR = 32'h00000040;
    item.WDATA  = 32'h12345678;
    item.WSTRB  = 4'b1111;
    item.AWPROT = 3'b000;
    item.ARPROT = 3'b000;
    item.BREADY = 1'b1;
    item.RREADY = 1'b1;

    drv_mbx.put(item);
    @(drv_done);


    // Test 4: Invalid Write, Invalid Read
    item = new();

    item.AWADDR = 32'h00000044;
    item.ARADDR = 32'h00000048;
    item.WDATA  = 32'h55555555;
    item.WSTRB  = 4'b1111;
    item.AWPROT = 3'b000;
    item.ARPROT = 3'b000;
    item.BREADY = 1'b1;
    item.RREADY = 1'b1;

    drv_mbx.put(item);
    @(drv_done);


    // Test 5: Large Invalid Write Address
    item = new();

    item.AWADDR = 32'hFFFFFFC0;
    item.ARADDR = 32'h00000000;
    item.WDATA  = 32'h00000000;
    item.WSTRB  = 4'b1111;
    item.AWPROT = 3'b000;
    item.ARPROT = 3'b000;
    item.BREADY = 1'b1;
    item.RREADY = 1'b1;

    drv_mbx.put(item);
    @(drv_done);


    $display("[Generator] Invalid address testing completed");

  endtask


  //Random Transactions
  task run();

    initialize_memory();
    invalid_address_test();

    for (int i = 0; i < num; i++) begin

      transaction item = new();

      if (!item.randomize())
        $fatal(1, "[Generator] Randomization failed!");

      $display("T=%0t [Generator] Loop:%0d/%0d create next item",
               $time, i+1, num);

      drv_mbx.put(item);
      @(drv_done);

    end

    $display("T=%0t [Generator] Done generation of %0d random items",
             $time, num);

  endtask

endclass