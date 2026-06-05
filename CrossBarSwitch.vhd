library ieee;
use ieee.numeric_std.all;
use work.Utils.all;

entity CrossBarSwitch is
  generic (
    NUM_PORTS  : positive := 5;
    DATA_WIDTH : positive := 12
    );
  port (
    inputs  : in  slv_array_t(0 to NUM_PORTS-1)(DATA_WIDTH-1 downto 0);
    outputs : out slv_array_t(0 to NUM_PORTS-1)(DATA_WIDTH-1 downto 0);
    selects : in  slv_array_t(0 to NUM_PORTS-1)(ceil_log2(NUM_PORTS)-1 downto 0)
    );

end entity CrossBarSwitch;
architecture csb of CrossBarSwitch is
begin
  mux : process (inputs, selects) is
    variable s_int, actual : integer;
  begin  -- process mux
    for i in 0 to NUM_PORTS-1 loop
      s_int        := to_integer(unsigned(selects(i)));
      outputs(i) <= inputs(s_int);
    end loop;
  end process mux;

end architecture csb;
