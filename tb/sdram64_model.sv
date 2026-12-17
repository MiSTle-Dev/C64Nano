module sdram64_model (
    input  wire        clk,
    input  wire        cke,
    input  wire        cs_n,
    input  wire        ras_n,
    input  wire        cas_n,
    input  wire        we_n,
    input  wire [10:0] addr,
    input  wire [1:0]  ba,
    input  wire [3:0]  dqm,
    inout  wire [31:0] dq
);
    localparam integer WORD_COUNT = 1 << 21;

    reg [31:0] memory [0:WORD_COUNT-1];
    reg [10:0] open_row [0:3];
    reg [3:0] bank_open = 4'b0000;
    reg [20:0] read_index;
    reg [1:0] read_countdown = 2'b00;
    reg read_pending = 1'b0;

    assign dq = read_pending && (read_countdown == 2'd1)
        ? memory[read_index]
        : 32'bz;

    always @(posedge clk) begin
        if (cke && !cs_n) begin
            case ({ras_n, cas_n, we_n})
                3'b011: begin
                    open_row[ba] <= addr;
                    bank_open[ba] <= 1'b1;
                end
                3'b010: begin
                    if (addr[10])
                        bank_open <= 4'b0000;
                    else
                        bank_open[ba] <= 1'b0;
                end
                3'b101: begin
                    if (bank_open[ba]) begin
                        read_index <= {ba, open_row[ba], addr[7:0]};
                        read_countdown <= 2'd2;
                        read_pending <= 1'b1;
                        if (addr[10])
                            bank_open[ba] <= 1'b0;
                    end
                end
                3'b100: begin
                    if (bank_open[ba]) begin
                        for (integer lane = 0; lane < 4; lane = lane + 1)
                            if (!dqm[lane])
                                memory[{ba, open_row[ba], addr[7:0]}][lane*8 +: 8]
                                    <= dq[lane*8 +: 8];
                        if (addr[10])
                            bank_open[ba] <= 1'b0;
                    end
                end
                default: begin
                end
            endcase
        end

        if (read_pending) begin
            if (read_countdown > 2'd1)
                read_countdown <= read_countdown - 1'b1;
            else begin
                read_countdown <= 2'd0;
                read_pending <= 1'b0;
            end
        end
    end
endmodule
