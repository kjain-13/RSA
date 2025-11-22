module exp_gen #(parameter width = 32)(
    input clk,
    input start,
    input reset,
    input next_msg,
    input [2*width-1:0] base,
    input [2*width-1:0] expo,
    input [2*width-1:0] N,
    output done,
    output reg [2*width-1:0] value
);

    localparam IDLE = 2'd0, CALC = 2'd1, FINISH = 2'd2;
    reg [1:0] state;
    reg [4*width-1:0] base_reg;
    reg [4*width-1:0] temp;
    reg [2*width-1:0] exponent_reg;
    reg [2*width-1:0] N_reg;

    always @(posedge clk) begin
        if (reset) begin
            state <= IDLE;
            value <= 0;
            base_reg <= 0;
            exponent_reg <= 0;
            temp <= 0;
            N_reg <= 0;
        end else begin
            case (state)
                IDLE: begin
                    if (start) begin
                            base_reg <= base % N;
                            value <= 1;
                            exponent_reg <= expo;
                            N_reg <= N;
                            state <= CALC;
                    end
                end

                CALC: begin
                    if (exponent_reg == 0) begin
                        state <= FINISH;
                    end else if (base == 0) begin
                        value <= 0;
                        state <= FINISH;
                    end
                    else begin
                        if (exponent_reg[0]) begin  
                            temp = value * base_reg;
                            value <= temp % N_reg;
                        end
                        exponent_reg <= exponent_reg >> 1;
                        base_reg <= (base_reg * base_reg) % N_reg;
                    end
                end

                FINISH: begin
                    value <= value % N_reg;
                    state <= (next_msg) ? IDLE : FINISH ;
                    // Value is final, stay here
                end
            endcase
        end
    end
    
initial begin
    $monitor("Time=%0t | state=%0d | base=%0d | expo=%0d | N=%0d | value=%0d | done=%b", 
             $time,state, base,expo, N, value,done);
end


    assign done = (state == FINISH);
  
endmodule
