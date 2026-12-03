library verilog;
use verilog.vl_types.all;
entity uart_rx is
    generic(
        CLOCK_HZ        : integer := 50000000;
        BAUD_RATE       : integer := 9600;
        CLKS_PER_BIT    : vl_logic_vector(31 downto 0)
    );
    port(
        clk             : in     vl_logic;
        reset           : in     vl_logic;
        rx              : in     vl_logic;
        data            : out    vl_logic_vector(7 downto 0);
        valid           : out    vl_logic;
        frame_err       : out    vl_logic
    );
    attribute mti_svvh_generic_type : integer;
    attribute mti_svvh_generic_type of CLOCK_HZ : constant is 2;
    attribute mti_svvh_generic_type of BAUD_RATE : constant is 2;
    attribute mti_svvh_generic_type of CLKS_PER_BIT : constant is 4;
end uart_rx;
