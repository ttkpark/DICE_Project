library verilog;
use verilog.vl_types.all;
entity P2_TOP is
    generic(
        CLOCK_HZ        : integer := 50000000;
        SENSOR_BAUD_RATE: integer := 9600;
        LOG_BAUD_RATE   : integer := 115200;
        POLL_CLKS       : vl_logic_vector(31 downto 0);
        TIMEOUT_CLKS    : vl_logic_vector(31 downto 0);
        DEBOUNCE_CLKS   : vl_logic_vector(31 downto 0);
        PROGRAM_HEX     : string  := "cargo.hex";
        DATA_HEX        : string  := "cargo_data.hex"
    );
    port(
        CLOCK_50        : in     vl_logic;
        RESET_N         : in     vl_logic;
        KEY1_N          : in     vl_logic;
        KEY2_N          : in     vl_logic;
        CPU_HOLD        : in     vl_logic;
        SENSOR_RX       : in     vl_logic;
        SENSOR_TX       : out    vl_logic;
        UART_TXD        : out    vl_logic;
        UART_RXD        : in     vl_logic;
        LEDR            : out    vl_logic_vector(17 downto 0);
        LEDG            : out    vl_logic_vector(8 downto 0);
        HEX0            : out    vl_logic_vector(6 downto 0);
        HEX1            : out    vl_logic_vector(6 downto 0);
        HEX2            : out    vl_logic_vector(6 downto 0);
        HEX3            : out    vl_logic_vector(6 downto 0);
        HEX4            : out    vl_logic_vector(6 downto 0);
        HEX5            : out    vl_logic_vector(6 downto 0);
        HEX6            : out    vl_logic_vector(6 downto 0);
        HEX7            : out    vl_logic_vector(6 downto 0)
    );
    attribute mti_svvh_generic_type : integer;
    attribute mti_svvh_generic_type of CLOCK_HZ : constant is 2;
    attribute mti_svvh_generic_type of SENSOR_BAUD_RATE : constant is 2;
    attribute mti_svvh_generic_type of LOG_BAUD_RATE : constant is 2;
    attribute mti_svvh_generic_type of POLL_CLKS : constant is 4;
    attribute mti_svvh_generic_type of TIMEOUT_CLKS : constant is 4;
    attribute mti_svvh_generic_type of DEBOUNCE_CLKS : constant is 4;
    attribute mti_svvh_generic_type of PROGRAM_HEX : constant is 1;
    attribute mti_svvh_generic_type of DATA_HEX : constant is 1;
end P2_TOP;
