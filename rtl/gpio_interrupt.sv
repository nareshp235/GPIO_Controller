
module gpio_interrupt #(
    parameter GPIO_WIDTH = 32
)(
    input  logic                  clk,
    input  logic                  gpio_rst_n,

    // Synchronized GPIO inputs
    input  logic [GPIO_WIDTH-1:0] gpio_in_sync,

    // Interrupt configuration
    input  logic [GPIO_WIDTH-1:0] irq_enable,
    input  logic [GPIO_WIDTH-1:0] irq_type,
    input  logic [GPIO_WIDTH-1:0] irq_polarity,

    // Software clear request (RW1C)
    input  logic [GPIO_WIDTH-1:0] irq_clear,

    // Interrupt outputs
    output logic [GPIO_WIDTH-1:0] irq_raw_status,
    output logic [GPIO_WIDTH-1:0] irq_status,
    output logic                  gpio_intr
);

    logic [GPIO_WIDTH-1:0] gpio_in_prev;
    logic [GPIO_WIDTH-1:0] irq_event;

    // ------------------------------------------------
    // 1. Store previous synchronized GPIO input
    // ------------------------------------------------

    always_ff @(posedge clk or negedge gpio_rst_n) begin
        if (!gpio_rst_n)
            gpio_in_prev <= '0;
        else
            gpio_in_prev <= gpio_in_sync;
    end

    // ------------------------------------------------
    // 2. Interrupt detection
    // ------------------------------------------------

    always_comb begin

        irq_raw_status = '0;

        for (int i = 0; i < GPIO_WIDTH; i++) begin

            if (irq_type[i]) begin

                // Edge-triggered interrupt

                if (irq_polarity[i]) begin
                    // Rising edge
                    irq_raw_status[i] =
                        ~gpio_in_prev[i] & gpio_in_sync[i];
                end
                else begin
                    // Falling edge
                    irq_raw_status[i] =
                        gpio_in_prev[i] & ~gpio_in_sync[i];
                end

            end
            else begin

                // Level-triggered interrupt

                if (irq_polarity[i]) begin
                    // High level
                    irq_raw_status[i] = gpio_in_sync[i];
                end
                else begin
                    // Low level
                    irq_raw_status[i] = ~gpio_in_sync[i];
                end

            end
        end
    end

    // ------------------------------------------------
    // 3. Pending interrupt status
    // ------------------------------------------------

    assign irq_event = irq_raw_status & irq_enable;

    always_ff @(posedge clk or negedge gpio_rst_n) begin

        if (!gpio_rst_n)
            irq_status <= '0;

        else
            irq_status <=
                (irq_status & ~irq_clear) | irq_event;

    end

    // ------------------------------------------------
    // 4. Combined interrupt to GIC
    // ------------------------------------------------

    assign gpio_intr = |(irq_status & irq_enable);

endmodule
