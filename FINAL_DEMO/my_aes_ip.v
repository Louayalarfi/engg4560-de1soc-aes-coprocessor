`timescale 1 ps / 1 ps
// my_aes_ip.v — APB Hardware Interface for AES-128 Coprocessor
// Register map (byte addresses, APB paddr is byte-addressed with 6-bit field):
//   0x00  control_reg  — write 1 to bit[0] to latch ciphertext
//   0x04  ptext0       — plaintext [127:96]
//   0x08  ptext1       — plaintext [ 95:64]
//   0x0C  ptext2       — plaintext [ 63:32]
//   0x10  ptext3       — plaintext [ 31: 0]
//   0x14  key0         — key       [127:96]
//   0x18  key1         — key       [ 95:64]
//   0x1C  key2         — key       [ 63:32]
//   0x20  key3         — key       [ 31: 0]
//   0x24  ctext0       — ciphertext[127:96]  (read-only)
//   0x28  ctext1       — ciphertext[ 95:64]  (read-only)
//   0x2C  ctext2       — ciphertext[ 63:32]  (read-only)
//   0x30  ctext3       — ciphertext[ 31: 0]  (read-only)
//   0x34  status_reg   — bit[0]=1 means ciphertext is latched and ready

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

    assign aps_s0_pready = 1'b1;  // No wait states; AES is combinational

    // --------------- Registers ---------------
    reg [31:0] control_reg;
    reg [31:0] status_reg;
    reg [31:0] ptext0, ptext1, ptext2, ptext3;
    reg [31:0] key0,   key1,   key2,   key3;
    reg [31:0] ctext0_r, ctext1_r, ctext2_r, ctext3_r;

    // --------------- Wire to AES core ---------------
    wire [127:0] ptext_bus = {ptext0, ptext1, ptext2, ptext3};
    wire [127:0] key_bus   = {key0,   key1,   key2,   key3};
    wire [127:0] ctext_bus;

    // --------------- AES coprocessor (combinational) ---------------
    my_aes128_coprocessor aes_core (
        .ptext    (ptext_bus),
        .key      (key_bus),
        .ctext_aes(ctext_bus)
    );

    // --------------- APB write + latch logic ---------------
    always @(posedge clock_clk or posedge reset_reset) begin
        if (reset_reset) begin
            control_reg <= 32'd0;
            status_reg  <= 32'd0;
            ptext0 <= 32'd0; ptext1 <= 32'd0;
            ptext2 <= 32'd0; ptext3 <= 32'd0;
            key0   <= 32'd0; key1   <= 32'd0;
            key2   <= 32'd0; key3   <= 32'd0;
            ctext0_r <= 32'd0; ctext1_r <= 32'd0;
            ctext2_r <= 32'd0; ctext3_r <= 32'd0;
        end
        else begin
            // Auto-clear the start bit after one cycle (self-clearing trigger)
            control_reg <= 32'd0;

            if (aps_s0_psel && aps_s0_penable && aps_s0_pwrite) begin
                case (aps_s0_paddr)
                    6'h00: control_reg <= aps_s0_pwdata;  // start trigger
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

            // Latch ciphertext when start bit is written
            // AES is fully combinational so result is already settled.
            // We sample it when the SW writes 1 to control_reg[0].
            if (aps_s0_psel && aps_s0_penable && aps_s0_pwrite &&
                (aps_s0_paddr == 6'h00) && aps_s0_pwdata[0]) begin
                ctext0_r   <= ctext_bus[127:96];
                ctext1_r   <= ctext_bus[ 95:64];
                ctext2_r   <= ctext_bus[ 63:32];
                ctext3_r   <= ctext_bus[ 31: 0];
                status_reg <= 32'h00000001;   // signal "ready"
            end
        end
    end

    // --------------- APB read (combinational) ---------------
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
            6'h24: aps_s0_prdata = ctext0_r;
            6'h28: aps_s0_prdata = ctext1_r;
            6'h2C: aps_s0_prdata = ctext2_r;
            6'h30: aps_s0_prdata = ctext3_r;
            6'h34: aps_s0_prdata = status_reg;
            default: aps_s0_prdata = 32'd0;
        endcase
    end

endmodule