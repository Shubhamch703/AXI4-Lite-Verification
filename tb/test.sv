class test;

  env e0;
  virtual axi4_lite_if vif;
  int num = 20;

  function new();

    e0 = new();

  endfunction

  task run();

    e0.vif = vif;
    e0.gen.num = num;
    e0.run();

  endtask

endclass