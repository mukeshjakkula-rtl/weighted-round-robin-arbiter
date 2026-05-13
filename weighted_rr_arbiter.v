module weighted_rr_arbiter(
  input logic clk,rst,
  input logic req0,req1,req2,req3,
  output logic [3:0]grant);

 logic [1:0]pointer;
 logic next_grant;
 logic [2:0]req1_weight,req2_weight,req3_weight;

always_ff@(posedge clk, negedge rst) begin
 if(!rst) begin
   pointer <= 2'b00;
 end else begin
   case(grant)
     4'b0001 : pointer <= 2'b01;
     4'b0010 : begin
       if(req1_weight < 3'd2) pointer <= 2'b10;
       else pointer <= 2'b01;
     end      
     4'b0100 : begin
       if(req2_weight <3'd3) pointer <= 2'b11;
       else pointer <= 2'b10;
     end   
     4'b1000 : begin
       if(req3_weight < 3'd4) pointer <= 2'b11;
       else pointer <= 2'b00;
     end   
     default : pointer <= 2'b00;
   endcase
 end 
end 

always_comb begin
 next_grant = 4'b0000;
 case(pointer)
   2'b00 : begin
     if(req0) next_grant = 4'b0001;
     else if(req1) next_grant = 4'b0010;
     else if(req2) next_grant = 4'b0100;
     else if(req3) next_grant = 4'b1000;
   end 

   2'b01 : begin
     if(req1) next_grant = 4'b0010;
     else if(req2) next_grant = 4'b0100;
     else if(req3) next_grant = 4'b1000;
     else if(req0) next_grant = 4'b0001;
   end 

   2'b10 : begin
     if(req2) next_grant = 4'b0100;
     else if(req3) next_grant = 4'b1000;
     else if(req0) next_grant = 4'b0001;
     else if(req1) next_grant = 4'b0010;
   end 

   2'b11 : begin
     if(req3) next_grant = 4'b1000;
     else if(req0) next_grant = 4'b0001;
     else if(req1) next_grant = 4'b0010;
     else if(req2) next_grant = 4'b0100;
   end 
 endcase
end 


always_ff@(posedge clk, negedge rst) begin
  if(!rst) begin
    grant <= 4'b0000;
    req1_weight <= 2'b00;
    req2_weight <= 2'b00;
    req3_weight <= 2'b00;
  end else begin
    grant <= next_grant;
    if(grant[1]) begin
      if(req1_weight == 3'd2) req1_weight <= 2'b00;
      else req1_weight <= req1_weight + 1'b1;
    end 

    if(grant[2]) begin
      if(req2_weight == 3'd3) req2_weight <= 2'b00;
      else req2_weight <= req2_weight + 1'b1;
    end 

    if(grant[3]) begin
      if(req3_weight == 3'd4) req3_weight <= 2'b00;
      else req3_weight <= req3_weight + 1'b1;
    end 
  end 
end 
endmodule 
