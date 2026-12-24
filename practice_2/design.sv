// Code your design here
module sync_fifo#(parameter WIDTH =8,
		      parameter Depth =16)
(input logic clk,rst,
		input logic [WIDTH-1:0]data_in,
		input logic rd_en,wr_en,
		output logic [WIDTH-1:0]data_out,
		output logic empty,full
	    );

  reg [WIDTH-1:0] mem [Depth-1:0];
  reg [4:0] rd_ptr=4'b0000;
  reg [4:0] wr_ptr=4'b0000;
  int i;
  assign full=((wr_ptr-rd_ptr)==Depth);
  assign empty =(wr_ptr==rd_ptr);

  always @(posedge clk,negedge rst)
    begin
      if(!rst)
        wr_ptr<=0;
      else if (wr_en && !full)
        begin
          mem[wr_ptr[3:0]]<=data_in;
          wr_ptr<=wr_ptr+1;
        end
    end


  always @(posedge clk,negedge rst)
    begin
      if(!rst)
        rd_ptr <= 0;
      else if(rd_en && !empty)
        begin
data_out<=mem[rd_ptr[3:0]];
          rd_ptr<=rd_ptr+1;
        end
    end
endmodule
