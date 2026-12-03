library verilog;
use verilog.vl_types.all;
entity tx_fifo is
    generic(
        CLOCK_HZ        : integer := 50000000;
        BAUD_RATE       : integer := 115200
    );
    port(
        clk             : in     vl_logic;
        reset           : in     vl_logic;
        wr              : in     vl_logic;
        din             : in     vl_logic_vector(7 downto 0);
        count           : out    vl_logic_vector(9 downto 0);
        tx              : out    vl_logic
    );
    attribute mti_svvh_generic_type : integer;
    attribute mti_svvh_generic_type of CLOCK_HZ : constant is 2;
    attribute mti_svvh_generic_type of BAUD_RATE : constant is 2;
end tx_fifo;
