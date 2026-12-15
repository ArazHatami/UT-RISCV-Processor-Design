module Main_Controller (
    input  wire [6:0] op,
    input  wire [2:0] funct3,
    input  wire [6:0] func7,
    input  wire       Zero,
    input  wire       Lt,
    input  wire       clk,
    input  wire       rst,

    output reg  [1:0] ImmSrc,
    output reg  [1:0] ALUopSel,
    output reg        MemWrite,
    output reg  [1:0] ResultSrc,
    output reg        RegWrite,
    output reg        PCSrc,
    output reg        wdregSrc,
    output reg        IR_write,
    output reg        OLDPC_write,
    output reg  [1:0] ALU_SRC_A,
    output reg  [1:0] ALU_SRC_B,
    output reg        AdrSrc,
    output reg        branch
);

parameter IF      = 5'd1;
parameter ID      = 5'd2;
parameter R_C3    = 5'd3;
parameter R_C4    = 5'd4;
parameter lw_C3   = 5'd5;
parameter lw_C4   = 5'd6;
parameter lw_C5   = 5'd7;
parameter I_C3    = 5'd8;
parameter I_C4    = 5'd9;
parameter Jalr_C3 = 5'd10;
parameter Jalr_C4 = 5'd11;
parameter Jalr_C5 = 5'd12;
parameter Sw_C3   = 5'd13;
parameter Sw_C4   = 5'd14;
parameter Jal_C3  = 5'd15;
parameter Jal_C4  = 5'd16;
parameter Jal_C5  = 5'd17;
parameter B_C3    = 5'd18;

reg [5:0] currentState = IF;
reg [5:0] nextState    = IF;

always @(posedge clk or posedge rst) begin
    if (rst)
        currentState <= IF;
    else
        currentState <= nextState;
end

always @(*) begin

    AdrSrc      = 0;
    MemWrite    = 0;
    IR_write    = 0;
    OLDPC_write = 0;
    ALU_SRC_A   = 0;
    ALU_SRC_B   = 0;
    PCSrc       = 0;
    RegWrite    = 0;
    wdregSrc    = 0;
    ImmSrc      = 0;
    ALUopSel    = 0;
    ResultSrc   = 0;
    branch      = 0;

    case (currentState)

    // Instruction Fetch
    IF: begin
        IR_write    = 1;
        OLDPC_write = 1;
        ALU_SRC_A   = 2'b00;  
        ALU_SRC_B   = 2'b10;  
        PCSrc       = 1;       
        ResultSrc   = 2'b01;   
        nextState   = ID;
    end

    // Instruction Decode 
    ID: begin
        ImmSrc    = 2'b11;    
        ALU_SRC_A = 2'b01;   
        ALU_SRC_B = 2'b01;   
       
        nextState =
            (op == 7'd51)  ? R_C3    :
            (op == 7'd19)  ? I_C3    :
            (op == 7'd3)   ? lw_C3   :
            (op == 7'd35)  ? Sw_C3   :
            (op == 7'd103) ? Jalr_C3 :
            (op == 7'd99)  ? B_C3    :
            (op == 7'd111) ? Jal_C3  :
            IF;
    end

    // R-type execute 
    R_C3: begin
        ALU_SRC_A = 2'b10;
        ALU_SRC_B = 2'b00;
        ALUopSel  = 2'b11;  
        nextState = R_C4;
    end

    R_C4: begin
        RegWrite  = 1;
        ResultSrc = 2'b00;   
        nextState = IF;
    end

    // Load (lw)
    lw_C3: begin
        ImmSrc    = 2'b00;    
        ALU_SRC_A = 2'b10;    
        ALU_SRC_B = 2'b01;   
        nextState = lw_C4;
    end

    lw_C4: begin
        AdrSrc    = 1;   
        ResultSrc = 2'b00;
        nextState = lw_C5;
    end

    lw_C5: begin
        RegWrite  = 1;
        ResultSrc = 2'b10;  
        nextState = IF;
    end

    // I-type ALU
    I_C3: begin
        ImmSrc    = 2'b00;
        ALU_SRC_A = 2'b10;
        ALU_SRC_B = 2'b01;
        ALUopSel  = 2'b10;    
        nextState = I_C4;
    end

    I_C4: begin
        RegWrite  = 1;
        ResultSrc = 2'b00;
        nextState = IF;
    end

    // Store (sw) 
    Sw_C3: begin
        ImmSrc    = 2'b01;   
        ALU_SRC_A = 2'b10;   
        ALU_SRC_B = 2'b01;    
        nextState = Sw_C4;
    end

    Sw_C4: begin
        AdrSrc    = 1;
        MemWrite  = 1;
        nextState = IF;
    end

    // Branch 
    B_C3: begin
        ALU_SRC_A = 2'b10;   
        ALU_SRC_B = 2'b00;    
        ALUopSel  = 2'b10;   
        branch = 1; 
        PCSrc =
            (funct3==3'b000) ?  Zero :  
            (funct3==3'b001) ? ~Zero :   
            (funct3==3'b100) ?  Lt   :   
            (funct3==3'b101) ? ~Lt   :   
            1'b0;
        nextState = IF;
    end

    // JAL 
    Jal_C3: begin
        ALU_SRC_A = 2'b01;  
        ALU_SRC_B = 2'b10;   
        nextState = Jal_C4;
    end

    Jal_C4: begin
        ImmSrc    = 2'b10;    
        ALU_SRC_A = 2'b01;    
        ALU_SRC_B = 2'b01;    
        ResultSrc = 2'b00;
        RegWrite  = 1;        
        nextState = Jal_C5;
    end

    Jal_C5: begin
        PCSrc     = 1;       
        ResultSrc = 2'b00;
        nextState = IF;
    end

    // JALR 
    Jalr_C3: begin
        ImmSrc    = 2'b00;   
        ALU_SRC_A = 2'b10;    
        ALU_SRC_B = 2'b01;   
        nextState = Jalr_C4;
    end

    Jalr_C4: begin
        ResultSrc = 2'b00;    
        PCSrc     = 1;       
        ALU_SRC_A = 2'b01;    
        ALU_SRC_B = 2'b10;   
        nextState = Jalr_C5;
    end

    Jalr_C5: begin
        RegWrite  = 1;       
        ResultSrc = 2'b00;
        nextState = IF;
    end

    endcase
end

endmodule