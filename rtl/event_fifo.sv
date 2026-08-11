module event_fifo #(parameter int FIFO_DEPTH=8) (
 input logic clk,input logic rst_n,input logic push,input logic pop,
 input logic [15:0] push_code,input logic [1:0] push_severity,
 output logic [15:0] out_code,output logic [1:0] out_severity,
 output logic empty,output logic full,output logic [$clog2(FIFO_DEPTH+1)-1:0] occupancy);
 localparam int PW=(FIFO_DEPTH<=2)?1:$clog2(FIFO_DEPTH);
 logic [15:0] codes[0:FIFO_DEPTH-1]; logic [1:0] severities[0:FIFO_DEPTH-1];
 logic [PW-1:0] wr_ptr,rd_ptr;
 function automatic [PW-1:0] bump(input [PW-1:0] p); if (p==FIFO_DEPTH-1) bump='0; else bump=p+1'b1; endfunction
 assign empty=(occupancy==0); assign full=(occupancy==FIFO_DEPTH);
 assign out_code=empty?'0:codes[rd_ptr]; assign out_severity=empty?'0:severities[rd_ptr];
 always_ff @(posedge clk or negedge rst_n) begin
  if(!rst_n) begin wr_ptr<='0; rd_ptr<='0; occupancy<='0; end
  else begin
   if(push) begin codes[wr_ptr]<=push_code; severities[wr_ptr]<=push_severity; wr_ptr<=bump(wr_ptr); end
   if(pop) rd_ptr<=bump(rd_ptr);
   case({push,pop}) 2'b10: occupancy<=occupancy+1'b1; 2'b01: occupancy<=occupancy-1'b1; default: occupancy<=occupancy; endcase
  end
 end
endmodule
