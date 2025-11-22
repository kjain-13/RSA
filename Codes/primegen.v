module prime_generator #(parameter width = 32)(
    input clk,
    input reset,
    input start,
    input [width-1:0] seed,        
    output reg [width-1:0] prime,  
    output reg done
);

    reg [width-1:0] candidate;
    reg [width-1:0] divisor;
    reg is_prime;
    reg [1:0] state;

    localparam IDLE = 0,
               CHECK_PRIME = 1,
               NEXT_CANDIDATE = 2,
               FINISH = 3;

    always @(posedge clk) begin
        if (reset) begin
            state <= IDLE;
            done <= 0;
            prime <= 0;
        end else begin
            case (state)
                IDLE: begin
                    if (start) begin
                        candidate <= (seed[0] == 0) ? seed + 1 : seed; 
                        state <= CHECK_PRIME;
                        divisor <= 3;
                        is_prime <= 1;
                    end
                end

                CHECK_PRIME: begin
                    if (divisor * divisor > candidate) begin
                        if (is_prime) begin
                            prime <= candidate;
                            done <= 1;
                            state <= FINISH;
                        end else begin
                            state <= NEXT_CANDIDATE;
                        end
                    end else begin
                        if (candidate % divisor == 0) begin
                            is_prime <= 0;
                        end
                        divisor <= divisor + 2;
                    end
                end

                NEXT_CANDIDATE: begin
                    candidate <= candidate + 2;
                    divisor <= 3;
                    is_prime <= 1;
                    state <= CHECK_PRIME;
                end

                FINISH: begin
                    
                end
            endcase
        end
    end
endmodule
