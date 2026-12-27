class driver;
  
  virtual axi4_lite_if.master vif;
  event drv_done;
  mailbox #(transaction) drv_mbx;
  
  //Initialize
  task initialize();

    vif.AWADDR  <= 0;
    vif.AWPROT  <= 0;
    vif.AWVALID <= 0;

    vif.WDATA   <= 0;
    vif.WSTRB   <= 0;
    vif.WVALID  <= 0;

    vif.BREADY  <= 0;

    vif.ARADDR  <= 0;
    vif.ARPROT  <= 0;
    vif.ARVALID <= 0;

    vif.RREADY  <= 0;

  endtask
  
  // Driver for Write Address
  task drive_aw(transaction item);

    @(negedge vif.ACLK);

    vif.AWADDR  <= item.AWADDR;
    vif.AWPROT  <= item.AWPROT;
    vif.AWVALID <= 1;

    do begin
      @(posedge vif.ACLK);
    end while (vif.AWREADY !== 1'b1);

    @(negedge vif.ACLK);

    vif.AWVALID <= 0;

  endtask
  
  //Driver for Write Data
  task drive_w(transaction item);

    @(negedge vif.ACLK);

    vif.WDATA  <= item.WDATA;
    vif.WSTRB  <= item.WSTRB;
    vif.WVALID <= 1;

    do begin
      @(posedge vif.ACLK);
    end while (vif.WREADY !== 1'b1);

    @(negedge vif.ACLK);

    vif.WVALID <= 0;

  endtask
  
  //Driver for Write Response
  task drive_b(transaction item);

    @(negedge vif.ACLK);

    vif.BREADY <= item.BREADY;
    
    if(item.BREADY==1'b0)begin
      
      repeat(3)@(negedge vif.ACLK);
      vif.BREADY <= 1'b1;
      
    end

    do begin
      @(posedge vif.ACLK);
    end while (vif.BVALID !== 1'b1);
    
    item.BRESP = vif.BRESP;
    
    @(negedge vif.ACLK);

    vif.BREADY <= 0;

  endtask
  
  //Driver for Read Address
  task drive_ar(transaction item);

    @(negedge vif.ACLK);

    vif.ARADDR  <= item.ARADDR;
    vif.ARPROT  <= item.ARPROT;
    vif.ARVALID <= 1;

    do begin
      @(posedge vif.ACLK);
    end while (vif.ARREADY !== 1'b1);

    @(negedge vif.ACLK);

    vif.ARVALID <= 0;

  endtask
  
  //Driver for Read Data
  task drive_r(transaction item);

    @(negedge vif.ACLK);

    vif.RREADY <= item.RREADY;
    
    if(item.RREADY==1'b0)begin
      
      repeat(3)@(negedge vif.ACLK);
      vif.RREADY <= 1'b1;
      
    end

    do begin
      @(posedge vif.ACLK);
    end while (vif.RVALID !== 1'b1);
    
    item.RDATA = vif.RDATA;
    item.RRESP = vif.RRESP;

    @(negedge vif.ACLK);

    vif.RREADY <= 0;

  endtask
  
  //Run All Drivers
  task run();

    $display("T=%0t [Driver] starting ...", $time);
    
    initialize();
    wait (vif.ARESETn === 1'b1);

    @(posedge vif.ACLK);

    forever begin

      transaction item;

      $display("T=%0t [Driver] waiting for item ...", $time);

      drv_mbx.get(item);

      item.ARESETn = vif.ARESETn;
      
 	  item.print("Driver");

      // Write transaction
      fork
        drive_aw(item);
        drive_w(item);
        drive_b(item);
      join

      // Read transaction
      fork
        drive_ar(item);
        drive_r(item);
      join

      ->drv_done;

    end
  endtask
  
endclass