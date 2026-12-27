class monitor;
  
  virtual axi4_lite_if.monitor vif;
  mailbox #(transaction) scb_mbx;
  mailbox #(transaction) cov_mbx;

  //Monitor AW Handshake
  task monitor_aw(transaction item);
    
    do begin
    	@(posedge vif.ACLK);
  	end while ({vif.ARESETn, vif.AWREADY, vif.AWVALID} !== 3'b111);
    
    item.ARESETn = vif.ARESETn;
    item.AWVALID = vif.AWVALID;
    item.AWREADY = vif.AWREADY;
    item.AWADDR = vif.AWADDR;
    item.AWPROT = vif.AWPROT;
    
  endtask

  //Monitor W Handshake
  task monitor_w(transaction item);
    
    do begin
    	@(posedge vif.ACLK);
  	end while ({vif.ARESETn, vif.WREADY, vif.WVALID} !== 3'b111);
    
    item.WVALID = vif.WVALID;
    item.WREADY = vif.WREADY;
    item.WDATA = vif.WDATA;
    item.WSTRB = vif.WSTRB;
    
  endtask
  
  //Monitor B Handshake
  task monitor_b(transaction item);
    
    do begin
    	@(posedge vif.ACLK);
    end while ({vif.ARESETn, vif.BREADY, vif.BVALID} !== 3'b111);
    
    item.BVALID = vif.BVALID;
    item.BREADY = vif.BREADY;
    item.BRESP = vif.BRESP;
    
  endtask
  
  //Monitor AR Handshake
  task monitor_ar(transaction item);
    
    do begin
    	@(posedge vif.ACLK);
    end while ({vif.ARESETn, vif.ARREADY, vif.ARVALID} !== 3'b111);
    
    item.ARVALID = vif.ARVALID;
    item.ARREADY = vif.ARREADY;
    item.ARADDR = vif.ARADDR;
    item.ARPROT = vif.ARPROT;
    
  endtask
  
  //Monitor R Handshake
  task monitor_r(transaction item);
    
    do begin
    	@(posedge vif.ACLK);
    end while ({vif.ARESETn, vif.RREADY, vif.RVALID} !== 3'b111);
    
    item.RVALID = vif.RVALID;
    item.RREADY = vif.RREADY;
    item.RDATA = vif.RDATA;
    item.RRESP = vif.RRESP;
    
  endtask
  
  //Run Monitor 
  task run();
    
    $display ("T=%0t [Monitor] starting ...", $time);

    forever begin
      
      transaction item = new;
      
      fork
        monitor_aw(item);
        monitor_w(item);
        monitor_b(item);
        monitor_ar(item);
        monitor_r(item);
      join
      
     
      item.print("Monitor");
      scb_mbx.put(item);
      cov_mbx.put(item);
     
    end
    
  endtask
  
endclass