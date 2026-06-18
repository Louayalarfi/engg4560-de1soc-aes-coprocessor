`timescale 1 ps / 1 ps

module my_aes_ip (
    input  wire [5:0]  aps_s0_paddr,
    input  wire        aps_s0_psel,
    input  wire        aps_s0_penable,
    input  wire        aps_s0_pwrite,
    input  wire [31:0] aps_s0_pwdata,
    output reg  [31:0] aps_s0_prdata,
    output wire        aps_s0_pready,
    input  wire        clock_clk,
    input  wire        reset_reset
);

    assign aps_s0_pready = 1'b1;

    reg [31:0] control_reg;
    reg [31:0] status_reg;

    reg [31:0] ptext0, ptext1, ptext2, ptext3;
    reg [31:0] key0,   key1,   key2,   key3;
    reg [31:0] ctext0, ctext1, ctext2, ctext3;

    wire [127:0] ptext_bus;
    wire [127:0] key_bus;
    wire [127:0] ctext_bus;

    assign ptext_bus = {ptext0, ptext1, ptext2, ptext3};
    assign key_bus   = {key0, key1, key2, key3};

    my_aes128_coprocessor aes_core (
        .ptext(ptext_bus),
        .key(key_bus),
        .ctext_aes(ctext_bus)
    );

    always @(posedge clock_clk or posedge reset_reset) begin
        if (reset_reset) begin
            control_reg <= 32'd0;
            status_reg  <= 32'd0;

            ptext0 <= 32'd0; ptext1 <= 32'd0; ptext2 <= 32'd0; ptext3 <= 32'd0;
            key0   <= 32'd0; key1   <= 32'd0; key2   <= 32'd0; key3   <= 32'd0;
            ctext0 <= 32'd0; ctext1 <= 32'd0; ctext2 <= 32'd0; ctext3 <= 32'd0;
        end
        else begin
            if (aps_s0_psel && aps_s0_penable && aps_s0_pwrite) begin
                case (aps_s0_paddr)
                    6'h00: control_reg <= aps_s0_pwdata;
                    6'h04: ptext0      <= aps_s0_pwdata;
                    6'h08: ptext1      <= aps_s0_pwdata;
                    6'h0C: ptext2      <= aps_s0_pwdata;
                    6'h10: ptext3      <= aps_s0_pwdata;
                    6'h14: key0        <= aps_s0_pwdata;
                    6'h18: key1        <= aps_s0_pwdata;
                    6'h1C: key2        <= aps_s0_pwdata;
                    6'h20: key3        <= aps_s0_pwdata;
                    default: ;
                endcase
            end

            if (control_reg[0]) begin
                ctext0 <= ctext_bus[127:96];
                ctext1 <= ctext_bus[95:64];
                ctext2 <= ctext_bus[63:32];
                ctext3 <= ctext_bus[31:0];
                status_reg <= 32'h00000001;
            end
            else begin
                status_reg <= 32'h00000000;
            end
        end
    end

    always @(*) begin
        case (aps_s0_paddr)
            6'h00: aps_s0_prdata = control_reg;
            6'h04: aps_s0_prdata = ptext0;
            6'h08: aps_s0_prdata = ptext1;
            6'h0C: aps_s0_prdata = ptext2;
            6'h10: aps_s0_prdata = ptext3;
            6'h14: aps_s0_prdata = key0;
            6'h18: aps_s0_prdata = key1;
            6'h1C: aps_s0_prdata = key2;
            6'h20: aps_s0_prdata = key3;
            6'h24: aps_s0_prdata = ctext0;
            6'h28: aps_s0_prdata = ctext1;
            6'h2C: aps_s0_prdata = ctext2;
            6'h30: aps_s0_prdata = ctext3;
            6'h34: aps_s0_prdata = status_reg;
            default: aps_s0_prdata = 32'd0;
        endcase
    end

endmodule