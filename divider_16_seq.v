module divider_16_seq (
    input  wire        clk,
    input  wire        reset,
    input  wire        start,
    input  wire [15:0] dividend,
    input  wire [15:0] divisor,
    output reg  [15:0] quotient,
    output reg         done,
    output reg         error
);


    reg [15:0] Q, R, D;
    reg [4:0]  bit_cnt;  // counts 0-16
    reg        busy;

    always @(posedge clk) begin
        if (reset) begin
            quotient <= 0;
            done     <= 0;
            error    <= 0;
            Q        <= 0;
            R        <= 0;
            D        <= 0;
            bit_cnt  <= 0;
            busy     <= 0;
        end else begin
            if (start && !busy) begin
                // Check divide by zero
                if (divisor == 0) begin
                    error <= 1;
                    done  <= 1;
                end else begin
                    busy     <= 1;
                    bit_cnt  <= 16;
                    Q        <= dividend;
                    D        <= divisor;
                    R        <= 0;
                    done     <= 0;
                    error    <= 0;
                end
            end else if (busy) begin
                // Shift R and Q
                R = (R << 1) | Q[15];  
                Q = Q << 1;
                // Subtract
                if (R >= D) begin
                    R = R - D;
                    Q[0] = 1;
                end else begin
                    // Restore
                    Q[0] = 0;
                end
                bit_cnt = bit_cnt - 1;
                if (bit_cnt == 0) begin
                    busy     <= 0;
                    quotient <= Q;
                    done     <= 1;
                end
            end
        end
    end
endmodule
