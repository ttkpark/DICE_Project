library verilog;
use verilog.vl_types.all;
entity uart_tx is
    generic(
        CLOCK_HZ        : integer := 50000000;
        BAUD_RATE       : integer := 9600;
        CLKS_PER_BIT    : vl_logic_vector(31 downto 0)
    );
    port(
        clk             : in     vl_logic;
        reset           : in     vl_logic;
        start           : in     vl_logic;
        data            : in     vl_logic_vector(7 downto 0);
        tx              : out    vl_logic;
        busy            : out    vl_logic
    );
    attribute mti_svvh_generic_type : integer;
    attribute mti_svvh_generic_type of CLOCK_HZ : constant is 2;
    attribute mti_svvh_generic_type of BAUD_RATE : constant is 2;
    attribute mti_svvh_generic_type of CLKS_PER_BIT : constant is 4;
end uart_tx;
