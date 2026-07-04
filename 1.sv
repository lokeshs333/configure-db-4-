`include "uvm_macros.svh"
import uvm_pkg::*;

//////////////////////////////////////////////////
// Environment component that reads a configuration
// value from the UVM configuration database.
//////////////////////////////////////////////////
class env extends uvm_env;
  `uvm_component_utils(env)
  
  int data;
  
  function new(string path = "env", uvm_component parent = null);
    super.new(path, parent);
  endfunction
  
  // Retrieve configuration data
  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    
    if (uvm_config_db#(int)::get(null, "uvm_test_top", "data", data))
      `uvm_info("ENV", $sformatf("Value of data : %0d", data), UVM_NONE)
    else
      `uvm_error("ENV", "Unable to access the value");
    
  endfunction
  
endclass

//////////////////////////////////////////////////
// Test component that creates the environment
// and stores a value in the configuration database.
//////////////////////////////////////////////////
class test extends uvm_test;
  `uvm_component_utils(test)
  
  env e;
  
  function new(string path = "test", uvm_component parent = null);
    super.new(path, parent);
  endfunction
  
  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // Create environment
    e = env::type_id::create("e", this);

    // Store configuration value
    uvm_config_db#(int)::set(null, "uvm_test_top", "data", 12);
    
  endfunction
  
endclass

//////////////////////////////////////////////////
// Top-level testbench
// Starts the UVM test.
//////////////////////////////////////////////////
module tb;
  
  initial begin
    run_test("test");
  end
  
endmodule



What this example demonstrates
uvm_config_db is used to share configuration data between UVM components.
set() stores the integer value 12 with the key "data" at the instance path "uvm_test_top".
get() retrieves the value using the same key and instance path.
If the value is found, it is printed; otherwise, a UVM error is reported.
This mechanism is commonly used to pass configuration values (such as virtual interfaces, addresses, or parameters) without directly connecting components.
