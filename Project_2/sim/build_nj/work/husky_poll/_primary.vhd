library verilog;
use verilog.vl_types.all;
entity husky_poll is
    generic(
        CLOCK_HZ        : integer := 50000000;
        BAUD_RATE       : integer := 9600;
        POLL_CLKS       : vl_logic_vector(31 downto 0);
        TIMEOUT_CLKS    : vl_logic_vector(31 downto 0)
    );
    port(
        clk             : in     vl_logic;
        reset           : in     vl_logic;
        rx              : in     vl_logic;
        tx              : out    vl_logic;
        seq             : out    vl_logic_vector(15 downto 0);
        count           : out    vl_logic_vector(3 downto 0);
        err             : out    vl_logic;
        rd_blk          : in     vl_logic_vector(2 downto 0);
        rd_fld          : in     vl_logic_vector(1 downto 0);
        rd_val          : out    vl_logic_vector(15 downto 0)
    );
    attribute mti_svvh_generic_type : integer;
    attribute mti_svvh_generic_type of CLOCK_HZ : constant is 2;
    attribute mti_svvh_generic_type of BAUD_RATE : constant is 2;
    attribute mti_svvh_generic_type of POLL_CLKS : constant is 4;
    attribute mti_svvh_generic_type of TIMEOUT_CLKS : constant is 4;
end husky_poll;
