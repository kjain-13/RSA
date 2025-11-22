`timescale 1ns/1ps

module main_tb;
  parameter width = 32;

// Inputs
  integer i;
  integer file;
    
  reg [2*width-1:0] msg_in;
  reg enc_dec;
  reg clk;
  reg reset;
  reg next_msg;
  reg [2*width-1:0] mem[0:10];


  wire done;
  wire [2*width-1:0] msg_out;
  
  // module under test
  main #(.width(width)) uut (
    .msg_in(msg_in),
    .reset(reset),
    .clk(clk),
    .enc_dec(enc_dec),
    .next_msg(next_msg),
    .done(done),
    .msg_out(msg_out)
  );

  // Clock generation
  initial begin
    $readmemh("input.data",mem);
    clk = 0;
    msg_in = 0;
    forever #5 clk = ~clk;  // 100 MHz clock
  end

  // Stimulus
initial begin
    file = $fopen("C:/Users/DeLL/Desktop/projects/lmniit_summerproject/output.txt", "w");
    if (file == 0) begin
        $display("Failed to open output.txt");
        $finish;
    end

    reset = 1;
    #15 reset = 0;
    
    for(i = 1; i <= 10 ; i = i+1) begin
        msg_in = mem[i];
        next_msg = 1;
        enc_dec = 1;
        #15 next_msg = 0;
        wait(done);
        $display("Trying to write: %h", msg_out);
        $fwrite(file, "encrypted msg : %h\n", msg_out);

        #50;
        msg_in = msg_out;
        enc_dec = 0;
        next_msg = 1;
        #15 next_msg = 0; 
        wait(done); 
        $display("Trying to write: %h", msg_out);
        $fwrite(file, "decrypted msg : %h\n", msg_out);

        #500;
    end

    $fdisplay(file, "Simulation finished.");
    $fclose(file);
    $finish;
end


endmodule
