module multiplicativeInverseEEA #(parameter width = 32)(input [2*width-1:0] a ,
                                input [2*width-1:0] b , 
                                input rst,
                                input clk ,
                                input start,
                                output reg done,
                                output reg [2*width-1:0] out);
  reg [2*width-1:0] Q , R , t , t1 = 0 , t2 = 1 , a_in , b_in;
  reg [1:0] state;
  
  localparam IDLE = 0, CALC = 1, FINISH = 2;

  always @(posedge clk) begin
        if(rst) begin
            state <= IDLE;
            done <= 0;
        end
        else begin
            case(state)
                IDLE: begin
                    if(start) begin
                        a_in <= a;
                        b_in <= b;
                        t1 <= 0;
                        t2 <= 1;
                        state <= CALC;
                        done <= 0;
                    end
                end
                CALC: begin
                    if(b_in != 0) begin
                        Q = a_in / b_in;
                        R = a_in % b_in;
                        t = t1 - (Q*t2);
                        a_in <= b_in;
                        b_in <= R;
                        t1 <= t2;
                        t2 <= t;
                    end
                    else begin
                        state <= FINISH;
                    end
                end
                FINISH: begin
                    done <= 1;
                    out <= (t1[width-1] == 1) ? t1+a : t1;
                end
            endcase
        end
  end                              
endmodule
