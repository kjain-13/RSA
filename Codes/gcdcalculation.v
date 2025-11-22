module calculategcd #(parameter width = 32)(
    input [2*width-1:0] a,         // φ(n)
    input clk,
    input start,
    input reset,
    input [width-1:0] seed,
    output reg [2*width-1:0] e,    // Suitable public exponent
    output reg done        // High when e is valid
);
    
    reg [2*width-1:0] candidate , b_reg;
    reg [2*width-1:0] temp , a_reg;
    reg [1:0] state;

    localparam IDLE = 0,
               CHECK_GCD = 1,
               NEXT_CANDIDATE = 2,
               FINISH = 3;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state <= IDLE;
            done <= 0;
            e <= 0;
        end else begin
            case (state)
                IDLE: begin
                    if (start) begin
                        candidate <= (seed[0] == 0) ? seed + 1 : seed; 
                        b_reg <= (seed[0] == 0) ? seed + 1 : seed; 
                        a_reg <= a;
                        state <= CHECK_GCD;
                    end
                end

                CHECK_GCD: begin
                     if (b_reg != 0) begin
                        temp = b_reg;
                        b_reg = a_reg % b_reg;
                        a_reg = temp;
                    end else begin
                        if (a_reg == 1) begin
                            e <= candidate;
                            done <= 1;
                            state <= FINISH;
                        end else begin
                            e <= candidate;
                            state <= NEXT_CANDIDATE;
                        end
                    end
                end

                NEXT_CANDIDATE: begin
                    candidate <= candidate + 2;
                    b_reg <= candidate + 2;
                    a_reg <= a;
                    state <= CHECK_GCD;
                end

                FINISH: begin
                    // HOLDS Value 
                end
            endcase
        end
    end

endmodule