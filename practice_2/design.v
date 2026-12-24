// Verilog-2001 equivalent of sync_fifo (WIDTH=8, Depth=16)
module sync_fifo #(
    parameter WIDTH = 8,
    parameter Depth = 16
) (
    input  wire             clk,
    input  wire             rst,      // Active-low async reset
    input  wire [WIDTH-1:0] data_in,
    input  wire             rd_en,
    input  wire             wr_en,
    output reg  [WIDTH-1:0] data_out,
    output wire             empty,
    output wire             full
);

    reg [WIDTH-1:0] mem [0:Depth-1];
    reg [4:0] rd_ptr;
    reg [4:0] wr_ptr;

    assign full  = ((wr_ptr - rd_ptr) == Depth);
    assign empty = (wr_ptr == rd_ptr);

    always @(posedge clk or negedge rst) begin
        if (!rst)
            wr_ptr <= 5'd0;
        else if (wr_en && !full) begin
            mem[wr_ptr[3:0]] <= data_in;
            wr_ptr <= wr_ptr + 5'd1;
        end
    end

    always @(posedge clk or negedge rst) begin
        if (!rst)
            rd_ptr <= 5'd0;
        else if (rd_en && !empty) begin
            data_out <= mem[rd_ptr[3:0]];
            rd_ptr <= rd_ptr + 5'd1;
        end
    end

endmodule
