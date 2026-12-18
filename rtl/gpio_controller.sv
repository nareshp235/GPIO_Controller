
module gpio_controller #(
    parameter GPIO_WIDTH = 32
)(
    input  logic                  clk,
    input  logic                  gpio_rst_n,

    // APB interface
    input  logic                  PSEL,
    input  logic                  PENABLE,
    input  logic                  PWRITE,
    input  logic [11:0]           PADDR,
    input  logic [31:0]           PWDATA,

    output logic [31:0]           PRDATA,
    output logic                  PREADY,
    output logic                  PSLVERR,

    // GPIO interface
    input  logic [GPIO_WIDTH-1:0] gpio_in,
    output logic [GPIO_WIDTH-1:0] gpio_out,
    output logic [GPIO_WIDTH-1:0] gpio_oe,

    // Interrupt output
    output logic                  gpio_intr
);

    // -----------------------------------------
    // Internal signals
    // -----------------------------------------

    // GPIO signals
    logic [GPIO_WIDTH-1:0] gpio_in_sync;
    logic [GPIO_WIDTH-1:0] gpio_data_in;
    logic [GPIO_WIDTH-1:0] gpio_data_out;
    logic [GPIO_WIDTH-1:0] gpio_direction;

    // Interrupt configuration
    logic [GPIO_WIDTH-1:0] irq_enable;
    logic [GPIO_WIDTH-1:0] irq_type;
    logic [GPIO_WIDTH-1:0] irq_polarity;

    // Interrupt status
    logic [GPIO_WIDTH-1:0] irq_raw_status;
    logic [GPIO_WIDTH-1:0] irq_status;
    logic [GPIO_WIDTH-1:0] irq_clear;

    // Register interface
    logic        reg_access;
    logic        reg_write;
    logic [11:0] reg_addr;
    logic [31:0] reg_wdata;
    logic [31:0] reg_rdata;
    logic        reg_error;

    // -----------------------------------------
    // 1. GPIO PORT IO
    // -----------------------------------------

    gpio_port_io #(
        .GPIO_WIDTH(GPIO_WIDTH)
    ) u_gpio_port_io (
        .clk             (clk),
        .gpio_rst_n      (gpio_rst_n),
        .gpio_in         (gpio_in),
        .gpio_direction  (gpio_direction),
        .gpio_data_out   (gpio_data_out),
        .gpio_data_in    (gpio_data_in),
        .gpio_in_sync    (gpio_in_sync),
        .gpio_out        (gpio_out),
        .gpio_oe         (gpio_oe)
    );

    // -----------------------------------------
    // 2. GPIO INTERRUPT
    // -----------------------------------------

    gpio_interrupt #(
        .GPIO_WIDTH(GPIO_WIDTH)
    ) u_gpio_interrupt (
        .clk             (clk),
        .gpio_rst_n      (gpio_rst_n),
        .gpio_in_sync    (gpio_in_sync),
        .irq_enable      (irq_enable),
        .irq_type        (irq_type),
        .irq_polarity    (irq_polarity),
        .irq_clear       (irq_clear),
        .irq_raw_status  (irq_raw_status),
        .irq_status      (irq_status),
        .gpio_intr       (gpio_intr)
    );

    // -----------------------------------------
    // 3. GPIO REGISTER BANK
    // -----------------------------------------

    gpio_registers #(
        .GPIO_WIDTH(GPIO_WIDTH)
    ) u_gpio_registers (
        .clk             (clk),
        .gpio_rst_n      (gpio_rst_n),

        .reg_access      (reg_access),
        .reg_write       (reg_write),
        .reg_addr        (reg_addr),
        .reg_wdata       (reg_wdata),
        .reg_rdata       (reg_rdata),
        .reg_error       (reg_error),

        .gpio_data_in    (gpio_data_in),

        .irq_status      (irq_status),
        .irq_raw_status  (irq_raw_status),

        .gpio_data_out   (gpio_data_out),
        .gpio_direction  (gpio_direction),
        .irq_enable      (irq_enable),
        .irq_type        (irq_type),
        .irq_polarity    (irq_polarity),

        .irq_clear       (irq_clear)
    );

    // -----------------------------------------
    // 4. APB SLAVE
    // -----------------------------------------

    gpio_apb_slave u_gpio_apb_slave (
        .PSEL       (PSEL),
        .PENABLE    (PENABLE),
        .PWRITE     (PWRITE),
        .PADDR      (PADDR),
        .PWDATA     (PWDATA),

        .PRDATA     (PRDATA),
        .PREADY     (PREADY),
        .PSLVERR    (PSLVERR),

        .reg_access (reg_access),
        .reg_write  (reg_write),
        .reg_addr   (reg_addr),
        .reg_wdata  (reg_wdata),

        .reg_rdata  (reg_rdata),
        .reg_error  (reg_error)
    );

endmodule
