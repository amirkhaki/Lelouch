library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.mesh_lut_pkg.all;
use work.Utils.all;
entity RoutingUnit_tb is

end entity RoutingUnit_tb;
architecture tb of RoutingUnit_tb is
  signal dst, out_port           : integer range 0 to NUM_ROUTERS-1;
  signal sig_inputs, sig_outputs : slv_array_t(0 to NUM_PORTS-1)(DATA_WIDTH-1 downto 0);
  signal sig_selects             : slv_array_t(0 to NUM_PORTS-1)(ceil_log2(NUM_PORTS)-1 downto 0);
  signal active_input            : integer := 3;
begin  -- architecture tb

  dut : entity work.RoutingUnit(arch)
    generic map (
      ID => 5)
    port map (
      dst      => dst,
      out_port => out_port);
  cb : entity work.CrossBarSwitch(csb)
    generic map (
      NUM_PORTS  => NUM_PORTS,
      DATA_WIDTH => DATA_WIDTH)
    port map (
      inputs  => sig_inputs,
      outputs => sig_outputs,
      selects => sig_selects);
  process is
  begin  -- process
    -- test only routing unit
    for i in 0 to NUM_PORTS-1 loop
      sig_inputs(i) <= x"000";
    end loop;
    sig_inputs(active_input) <= x"FAF";
    for i in 0 to 15 loop
      dst <= i;
      wait for 40 ns;
    end loop;
    wait;
  end process;
  process(out_port, active_input)
  begin
    for i in 0 to NUM_PORTS-1 loop
      sig_selects(i) <= (others => '0');
    end loop;
    sig_selects(out_port) <= std_logic_vector(to_unsigned(active_input, ceil_log2(NUM_PORTS)));
  end process;

end architecture tb;
