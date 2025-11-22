`timescale 1ns / 1ps

module main #(parameter width = 32)(
    input [2*width-1:0] msg_in,
    input clk,
    input reset,
    input enc_dec,
    input next_msg,
    output done,
    output reg [2*width-1:0] msg_out
);

  localparam idle = 0,
             primegen = 1,
             phigeneration = 2,
             encryption = 3,
             finish = 4;
             
  reg [2:0] state;
  reg [width-1:0] seed1;
  reg [width-1:0] seed2;
  reg [2*width-1:0] exp;
  reg [width-1:0] seedencry;
  reg [2*width-1:0] phi_n , N;
  reg start,encrystart;
  reg phi_gen;

  // Output
  wire [width-1:0] prime1;
  wire [width-1:0] prime2;
  
  wire [2*width-1:0] e,d;
  wire done1;
  wire done2;
//  wire doneencry;
  wire gcd_calculated , d_calculated;
  wire [2*width-1:0] msgoutput;
  
prime_generator #(.width(width)) seedgen1(.clk(clk),.reset(reset),.start(start),.seed(seed1),.prime(prime1),.done(done1));
prime_generator #(.width(width)) seedgen2(.clk(clk),.reset(reset),.start(start),.seed(seed2),.prime(prime2),.done(done2));
  
  
calculategcd #(.width(width)) gcd(.a(phi_n),.clk(clk),.start(phi_gen),.reset(reset),.seed(seedencry),.e(e),.done(gcd_calculated));
multiplicativeInverseEEA #(.width(width))eea(.a(phi_n),.b(e),.rst(reset),.clk(clk),.start(gcd_calculated),.done(d_calculated),.out(d));

exp_gen #(.width(width)) encdec(
.clk(clk),
.start(encrystart),
.reset(reset),.next_msg(next_msg),
.base(msg_in),.expo(exp),
.N(N),.done(done),
.value(msgoutput)
);
  
  always @(posedge clk) begin
    if(reset) begin
        state = idle;
        start = 0;
        seed1 = 1;seed2 = 1;
        msg_out = 0;
    end
    else begin
        case(state)
            idle: begin
                state = primegen;
            end
            primegen: begin
                seed1 = 48000000;
                seed2 = 69000000;
                seedencry = 111000;
                start = 1;
                state = (done1 & done2) ? phigeneration : primegen; 
            end
            phigeneration: begin
                start = 0;
                N = prime1*prime2;
                phi_n = (prime1-1)*(prime2-1);
                phi_gen = 1;
                state = encryption;
            end
            encryption:begin
                exp = (enc_dec) ? e : d ;
                encrystart = (d_calculated & gcd_calculated) ? 1 : 0 ;
                state = (d_calculated & gcd_calculated) ? finish : encryption;
            end
            finish:begin
                // hold values
                encrystart = 0;
                msg_out = msgoutput;
                state = (next_msg) ? encryption : finish; 
            end 
        endcase
    end
  end
  
  initial begin
    $monitor("RSA Parameters:\nd = %h\ne = %h\np = %h\nq = %h\nphi_n = %h\nN = %h", d, e, prime1, prime2, msg_in, N);
  end 
  
endmodule
