module coalescer_ctrl #(parameter int COUNTER_WIDTH=32) (
 input logic clk,input logic rst_n,input logic enable,input logic accepted,input logic dropped,
 input logic irq_ack,input logic clear_overflow,input logic clear_counters,
 input logic [15:0] threshold,input logic [31:0] timeout_cycles,
 output logic irq,output logic irq_pending,output logic overflow_sticky,
 output logic [COUNTER_WIDTH-1:0] pending_count,total_accepted,total_dropped,
 output logic epoch_active,output logic [31:0] timeout_count);
 localparam logic [COUNTER_WIDTH-1:0] MAX={COUNTER_WIDTH{1'b1}};
 function automatic logic [COUNTER_WIDTH-1:0] sat_inc(input logic [COUNTER_WIDTH-1:0] v); if(v==MAX) sat_inc=MAX; else sat_inc=v+1'b1; endfunction
 always_ff @(posedge clk or negedge rst_n) begin
  if(!rst_n) begin irq_pending<=0;overflow_sticky<=0;pending_count<='0;total_accepted<='0;total_dropped<='0;epoch_active<=0;timeout_count<='0; end
  else if(!enable) begin irq_pending<=0;pending_count<='0;epoch_active<=0;timeout_count<='0; if(dropped) begin overflow_sticky<=1; total_dropped<=sat_inc(total_dropped); end else if(clear_overflow) overflow_sticky<=0; if(clear_counters) begin total_accepted<='0;total_dropped<='0; end
  else begin
   if(clear_counters) begin total_accepted<='0; total_dropped='0; end
   if(dropped) begin overflow_sticky<=1; if(!clear_counters) total_dropped<=sat_inc(total_dropped); end else if(clear_overflow) overflow_sticky<=0;
   if(irq_ack) begin irq_pending<=0;pending_count<='0;epoch_active<=0;timeout_count<='0; end
   if(accepted) begin
    if(!clear_counters) total_accepted<=sat_inc(total_accepted);
    if(irq_ack) begin pending_count<= {{(COUNTER_WIDTH-1){1'b0}},1b1}; epoch_active<=1; timeout_count<=0; if(threshold<=1) irq_pending<=1; end
    else begin
     pending_count<=sat_inc(pending_count); if(!epoch_active) begin epoch_active<=1;timeout_count<=0; end
     if((pending_count+1b1)>=threshold) irq_pending<=1;
    end
   end
   if(epoch_active && !irq_pending && !irq_ack && !accepted && timeout_cycles!=0) begin
    if(timeout_count+1 >= timeout_cycles) irq_pending<=1; else timeout_count<=timeout_count+1;
   end
  end
 end
 assign irq=irq_pending;
endmodule
