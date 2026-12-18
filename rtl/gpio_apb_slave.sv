
module gpio_apb_slave (
    input  logic        clk,
    input  logic        gpio_rst_n,

    // APB interface
    input  logic        PSEL,
    input  logic        PENABLE,
    input  logic        PWRITE,
    input  logic [11:0] PADDR,
    input  logic [31:0] PWDATA,

    output logic [31:0] PRDATA,
    output logic        PREADY,
    output logic        PSLVERR,

    // Register bank interface
    output logic        reg_access,
    output logic        reg_write,
    output logic [11:0] reg_addr,
    output logic [31:0] reg_wdata,

    input  logic [31:0] reg_rdata,
    input  logic        reg_error
);

    // APB access phase
    assign reg_access = PSEL && PENABLE;

    // Forward APB control and data to register bank
    assign reg_write = PWRITE;
    assign reg_addr  = PADDR;
    assign reg_wdata = PWDATA;

    // Zero-wait-state APB slave
    assign PREADY = 1'b1;

    // Read data from register bank
    assign PRDATA = reg_rdata;

    // Report invalid register accesses
    assign PSLVERR = reg_access && reg_error;

endmodule
