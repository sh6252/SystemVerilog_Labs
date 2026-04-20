module parallel_to_serial
(

data_in mbus_in,
data_out mbus_out

);
reg [7:0] shift_register;
always_ff @(posedge mbus_in.clk) begin
  if (mbus_in.load)begin
    shift_register <= mbus_in.parallel_in;
    end
  else
    shift_register <= {1'b0, shift_register[7:1]}; // shift ימינה
end
assign mbus_out.serial_out = shift_register[0];
assign mbus_in.serial_out = shift_register[0];




endmodule

