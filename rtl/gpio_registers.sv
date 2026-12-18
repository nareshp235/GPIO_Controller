
module gpio_registers #(
    parameter GPIO_WIDTH = 32
)(
    input  logic                  clk,
    input  logic                  gpio_rst_n,

    // Register access interface from APB slave
    input  logic                  reg_access,
    input  logic                  reg_write,
    input  logic [11:0]           reg_addr,
    input  logic [31:0]           reg_wdata,
    output logic [31:0]           reg_rdata,
    output logic                  reg_error,

    // GPIO input data
    input  logic [GPIO_WIDTH-1:0] gpio_data_in,

    // Interrupt status inputs
    input  logic [GPIO_WIDTH-1:0] irq_status,
    input  logic [GPIO_WIDTH-1:0] irq_raw_status,

    // Configuration outputs to other modules
    output logic [GPIO_WIDTH-1:0] gpio_data_out,
    output logic [GPIO_WIDTH-1:0] gpio_direction,
    output logic [GPIO_WIDTH-1:0] irq_enable,
    output logic [GPIO_WIDTH-1:0] irq_type,
    output logic [GPIO_WIDTH-1:0] irq_polarity,

    // Clear request to interrupt module
    output logic [GPIO_WIDTH-1:0] irq_clear
);

    // Register address offsets
    localparam GPIO_DATA_IN_ADDR       = 12'h000;
    localparam GPIO_DATA_OUT_ADDR      = 12'h004;
    localparam GPIO_DIRECTION_ADDR    = 12'h008;
    localparam GPIO_IRQ_ENABLE_ADDR   = 12'h00C;
    localparam GPIO_IRQ_TYPE_ADDR     = 12'h010;
    localparam GPIO_IRQ_POLARITY_ADDR = 12'h014;
    localparam GPIO_IRQ_STATUS_ADDR   = 12'h018;
    localparam GPIO_IRQ_RAW_ADDR      = 12'h01C;
    localparam GPIO_SET_ADDR          = 12'h020;
    localparam GPIO_CLEAR_ADDR        = 12'h024;

    // ------------------------------------------------
    // Register access validation
    // ------------------------------------------------

    always_comb begin
        reg_error = 1'b0;

        if (reg_access) begin
            case (reg_addr)

                GPIO_DATA_IN_ADDR,
                GPIO_IRQ_RAW_ADDR: begin
                    // Read-only registers
                    if (reg_write)
                        reg_error = 1'b1;
                end

                GPIO_DATA_OUT_ADDR,
                GPIO_DIRECTION_ADDR,
                GPIO_IRQ_ENABLE_ADDR,
                GPIO_IRQ_TYPE_ADDR,
                GPIO_IRQ_POLARITY_ADDR,
                GPIO_IRQ_STATUS_ADDR: begin
                    // Read/write registers
                end

                GPIO_SET_ADDR,
                GPIO_CLEAR_ADDR: begin
                    // Write-only registers
                    if (!reg_write)
                        reg_error = 1'b1;
                end

                default: begin
                    // Invalid address
                    reg_error = 1'b1;
                end

            endcase
        end
    end

    // ------------------------------------------------
    // Register write logic
    // ------------------------------------------------

    always_ff @(posedge clk or negedge gpio_rst_n) begin

        if (!gpio_rst_n) begin
            gpio_data_out   <= '0;
            gpio_direction  <= '0;
            irq_enable      <= '0;
            irq_type        <= '0;
            irq_polarity    <= '0;
        end
        else if (reg_access && reg_write && !reg_error) begin

            case (reg_addr)

                GPIO_DATA_OUT_ADDR:
                    gpio_data_out <= reg_wdata[GPIO_WIDTH-1:0];

                GPIO_DIRECTION_ADDR:
                    gpio_direction <= reg_wdata[GPIO_WIDTH-1:0];

                GPIO_IRQ_ENABLE_ADDR:
                    irq_enable <= reg_wdata[GPIO_WIDTH-1:0];

                GPIO_IRQ_TYPE_ADDR:
                    irq_type <= reg_wdata[GPIO_WIDTH-1:0];

                GPIO_IRQ_POLARITY_ADDR:
                    irq_polarity <= reg_wdata[GPIO_WIDTH-1:0];

                GPIO_SET_ADDR:
                    gpio_data_out <=
                        gpio_data_out | reg_wdata[GPIO_WIDTH-1:0];

                GPIO_CLEAR_ADDR:
                    gpio_data_out <=
                        gpio_data_out & ~reg_wdata[GPIO_WIDTH-1:0];

                default: begin
                    // No register update
                end

            endcase
        end
    end

    // ------------------------------------------------
    // Interrupt status clear request
    // ------------------------------------------------

    always_comb begin
        irq_clear = '0;

        if (reg_access && reg_write && !reg_error &&
            reg_addr == GPIO_IRQ_STATUS_ADDR) begin

            irq_clear = reg_wdata[GPIO_WIDTH-1:0];

        end
    end

    // ------------------------------------------------
    // Register read mux
    // ------------------------------------------------

    always_comb begin

        reg_rdata = 32'h0000_0000;

        case (reg_addr)

            GPIO_DATA_IN_ADDR:
                reg_rdata = gpio_data_in;

            GPIO_DATA_OUT_ADDR:
                reg_rdata = gpio_data_out;

            GPIO_DIRECTION_ADDR:
                reg_rdata = gpio_direction;

            GPIO_IRQ_ENABLE_ADDR:
                reg_rdata = irq_enable;

            GPIO_IRQ_TYPE_ADDR:
                reg_rdata = irq_type;

            GPIO_IRQ_POLARITY_ADDR:
                reg_rdata = irq_polarity;

            GPIO_IRQ_STATUS_ADDR:
                reg_rdata = irq_status;

            GPIO_IRQ_RAW_ADDR:
                reg_rdata = irq_raw_status;

            default:
                reg_rdata = 32'h0000_0000;

        endcase
    end

endmodule
