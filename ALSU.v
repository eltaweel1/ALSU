// ALSU is a logic unit that can perform logical, arithmetic, and shift operations on input ports
module alsu(clk, rst, A, B, opcode, cin, serial_in, red_op_A, red_op_B, bypass_A, bypass_B, direction, leds, out);

//parameter 
parameter INPUT_PRIORITY = 1; // A = 1 & B = 0
parameter FULL_ADDER = 1;     // ON = 1 & OFF = 0

//inputs 
input clk, rst;
input [2 : 0] A, B, opcode;
input cin; //carry in bit only valid to be used if the parameter FULL_ADDER is "ON" 
input serial_in; //serial in bit used in shift only 
input red_op_A, red_op_B;
input bypass_A, bypass_B;
input direction;

//outputs
output reg [15 : 0] leds;
output reg [5 : 0] out;

/*
Each input bit except for the clk and rst will be sampled at the rising edge before
any processing so a D-FF is expected for each input bit at the design entry.
*/

//intranal signal -> ff stand for flip_flop :) 
reg [2 : 0] A_ff, B_ff, opcode_ff;
reg cin_ff; 
reg serial_in_ff;
reg red_op_A_ff, red_op_B_ff;
reg bypass_A_ff, bypass_B_ff;
reg direction_ff;
reg [5:0] out_prev;

always@(posedge clk or posedge rst) begin 
    if(rst) begin 
        A_ff <= 3'b000;
        B_ff <= 3'b000;
        opcode_ff <= 3'b000;
        cin_ff <= 1'b0;
        serial_in_ff <= 1'b0;
        red_op_A_ff <= 1'b0;
        red_op_B_ff <= 1'b0;
        bypass_A_ff <= 1'b0;
        bypass_B_ff <= 1'b0;
        direction_ff <= 1'b0;
        out_prev <= 6'b0;

    end 
    else begin 
        A_ff <= A;
        B_ff <= B;
        opcode_ff <= opcode;
        cin_ff <= cin;
        serial_in_ff <= serial_in;
        red_op_A_ff <= red_op_A;
        red_op_B_ff <= red_op_B;
        bypass_A_ff <= bypass_A;
        bypass_B_ff <= bypass_B;
        direction_ff <= direction;
        out_prev <= out;
    end 
end 

always@(posedge clk or posedge rst) begin 
    if(rst) begin 
        out <= 6'b0;
        leds <= 16'b0;
    end 
    else begin 
        case(opcode_ff)

            //AND
            3'b000  : begin 
                if(bypass_A_ff && bypass_B_ff) begin 
                    if(INPUT_PRIORITY) begin 
                        out <= A_ff;
                    end 
                    else begin 
                        out <= B_ff;
                    end 
                end
                else if(bypass_A_ff) begin 
                    out <= A_ff;
                end 
                else if(bypass_B_ff) begin 
                    out <= B_ff;
                end 

                else if (red_op_A_ff && red_op_B_ff) begin 
                    if(INPUT_PRIORITY) begin 
                        out <= &A_ff;
                    end 
                    else begin 
                        out <= &B_ff;
                    end 
                end 
                else if(red_op_A_ff) begin 
                    out <= &A_ff;
                end 
                else if(red_op_B_ff) begin 
                    out <= &B_ff;
                end 

                else begin
                    out <= A_ff & B_ff; 
                end 
            end 

            //XOR
            3'b001  : begin 
                if(bypass_A_ff && bypass_B_ff) begin 
                    if(INPUT_PRIORITY) begin 
                        out <= A_ff;
                    end 
                    else begin 
                        out <= B_ff;
                    end 
                end 
                else if (bypass_A_ff) begin 
                    out <= A_ff;
                end 
                else if(bypass_B_ff) begin 
                    out <= B_ff;
                end 

                else if (red_op_A_ff && red_op_B_ff) begin 
                    if(INPUT_PRIORITY) begin 
                        out <= ^A_ff;
                    end 
                    else begin 
                        out <= ^B_ff;
                    end 
                end 
                else if(red_op_A_ff) begin 
                    out <= ^A_ff;
                end 
                else if(red_op_B_ff) begin 
                    out <= ^B_ff;
                end 
                else begin
                    out <= A_ff ^ B_ff; 
                end 
            end 

            //Addition
            3'b010  : begin
                if(bypass_A_ff && bypass_B_ff) begin 
                    if(INPUT_PRIORITY) begin 
                        out <= A_ff;
                    end 
                    else begin 
                        out <= B_ff;
                    end 
                end  
                else if(bypass_A_ff) begin 
                    out <= A_ff;
                end 
                else if(bypass_B_ff) begin 
                    out <= B_ff;
                end 
                else if(red_op_A_ff || red_op_B_ff) begin 
                    //invalid -> blinking leds & out bits are set to low
                    // blinking for invalid case (simulation only)
                    // and doesn't work for real FPGA 
                    leds <= ~leds;
                    out  <= 6'b0;

                end 
                else if(FULL_ADDER) begin 
                    out <= A_ff + B_ff + cin_ff;
                end 
                else begin 
                    out <= A_ff + B_ff;
                end 
            end 

            //multiplication 
            3'b011  : begin 
                if(bypass_A_ff && bypass_B_ff) begin 
                    if(INPUT_PRIORITY) begin 
                        out <= A_ff;
                    end 
                    else begin 
                        out <= B_ff;
                    end 
                end  
                else if(bypass_A_ff) begin 
                    out <= A_ff;
                end 
                else if(bypass_B_ff) begin 
                    out <= B_ff;
                end 
                else if(red_op_A_ff || red_op_B_ff) begin 
                    //invalid -> blinking leds & out bits are set to low
                    // blinking for invalid case (simulation only)
                    // and doesn't work for real FPGA 
                    leds <= ~leds;
                    out  <= 6'b0;
                end 
                else begin 
                    out <= A_ff * B_ff;
                end 
            end 

            //shift out by 1 bit 
            3'b100  : begin
                if(bypass_A_ff && bypass_B_ff) begin 
                    if(INPUT_PRIORITY) begin 
                        out <= A_ff;
                    end 
                    else begin 
                        out <= B_ff;
                    end 
                end  
                else if(bypass_A_ff) begin 
                    out <= A_ff;
                end 
                else if(bypass_B_ff) begin 
                    out <= B_ff;
                end 
                else if(red_op_A_ff || red_op_B_ff) begin 
                    //invalid -> blinking leds & out bits are set to low
                    // blinking for invalid case (simulation only)
                    // and doesn't work for real FPGA 
                    leds <= ~leds;
                    out  <= 6'b0;
                end 
                else if(direction_ff) begin 
                    out <= {out_prev[4 : 0] , serial_in_ff};
                end 
                else begin 
                    out <= {serial_in_ff, out_prev[5 : 1]};
                end 
            end 

            //rotate out by 1 bit
            3'b101  : begin
                if(bypass_A_ff && bypass_B_ff) begin 
                    if(INPUT_PRIORITY) begin 
                        out <= A_ff;
                    end 
                    else begin 
                        out <= B_ff;
                    end 
                end  
                else if(bypass_A_ff) begin 
                    out <= A_ff;
                end 
                else if(bypass_B_ff) begin 
                    out <= B_ff;
                end 
                else if(red_op_A_ff || red_op_B_ff) begin 
                    //invalid -> blinking leds & out bits are set to low
                    // blinking for invalid case (simulation only)
                    // and doesn't work for real FPGA 
                    leds <= ~leds;
                    out  <= 6'b0;
                end 
                else if(direction_ff) begin 
                    out <= {out_prev[4 : 0] , out_prev[5]};
                end 
                else begin 
                    out <= {out_prev[0], out_prev[5 : 1]};
                end 
            end 

            //invalid opcode 
            3'b110  : begin 
                //invalid -> blinking leds & out bits are set to low
                // blinking for invalid case (simulation only)
                // and doesn't work for real FPGA 
                leds <= ~leds;
                out  <= 6'b0;
            end 

            //invalid opcode 
            3'b111  : begin 
                //invalid -> blinking leds & out bits are set to low
                // blinking for invalid case (simulation only)
                // and doesn't work for real FPGA 
                leds <= ~leds;
                out  <= 6'b0;
            end 

            default : begin 
                leds <= 16'bx;
                out  <= 6'b0;
            end 
        endcase 
    end 
end 

endmodule 