
module gpio_port_io #(
    parameter GPIO_WIDTH = 32
)(
    input  logic                  clk,
    input  logic                  gpio_rst_n,

    // External GPIO inputs
    input  logic [GPIO_WIDTH-1:0] gpio_in,

    // Configuration registers
    input  logic [GPIO_WIDTH-1:0] gpio_direction,
    input  logic [GPIO_WIDTH-1:0] gpio_data_out,

    // Sampled input data
    output logic [GPIO_WIDTH-1:0] gpio_data_in,

    // External GPIO outputs
    output logic [GPIO_WIDTH-1:0] gpio_out,
    output logic [GPIO_WIDTH-1:0] gpio_oe
);

    logic [GPIO_WIDTH-1:0] gpio_in_meta;
    logic [GPIO_WIDTH-1:0] gpio_in_sync;

    // Two-stage GPIO input synchronizer
    always_ff @(posedge clk or negedge gpio_rst_n) begin
        if (!gpio_rst_n) begin
            gpio_in_meta <= '0;
            gpio_in_sync <= '0;
        end
        else begin
            gpio_in_meta <= gpio_in;
            gpio_in_sync <= gpio_in_meta;
        end
    end

    // Sampled GPIO input
    assign gpio_data_in = gpio_in_sync;

    // GPIO output data
    assign gpio_out = gpio_data_out;

    // GPIO output enable
    assign gpio_oe = gpio_direction;

endmodule
