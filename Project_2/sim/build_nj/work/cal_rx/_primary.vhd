library verilog;
use verilog.vl_types.all;
entity cal_rx is
    generic(
        CLOCK_HZ        : integer := 50000000;
        BAUD_RATE       : integer := 115200;
        N               : integer := 27
    );
    port(
        clk             : in     vl_logic;
        reset           : in     vl_logic;
        rx              : in     vl_logic;
        seq             : out    vl_logic_vector(7 downto 0);
        hdr             : out    vl_logic_vector(7 downto 0);
        rd_idx          : in     vl_logic_vector(4 downto 0);
        rd_val          : out    vl_logic_vector(11 downto 0)
    );
    attribute mti_svvh_generic_type : integer;
    attribute mti_svvh_generic_type of CLOCK_HZ : constant is 2;
    attribute mti_svvh_generic_type of BAUD_RATE : constant is 2;
    attribute mti_svvh_generic_type of N : constant is 2;
end cal_rx;
