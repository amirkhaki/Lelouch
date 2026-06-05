use work.Utils.all;
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_crossbar is
end entity tb_crossbar;

architecture arch of tb_crossbar is

component CrossBarSwitch is
  generic (
    NUM_PORTS : positive := 5;
    DATA_WIDTH : positive := 12
    );
  port (
    inputs : in slv_array_t(0 to NUM_PORTS-1)(DATA_WIDTH-1 downto 0);
    outputs : out slv_array_t(0 to NUM_PORTS-1)(DATA_WIDTH-1 downto 0);
    selects : in slv_array_t(0 to NUM_PORTS-1)(ceil_log2(NUM_PORTS-1)-1 downto 0)
    );
end component CrossBarSwitch;
constant PORTS : positive := 5;
constant WIDTH : positive := 12;
signal sig_inputs, sig_outputs : slv_array_t(0 to PORTS-1)(WIDTH-1 downto 0);
signal sig_selects : slv_array_t(0 to PORTS-1)(ceil_log2(PORTS)-1 downto 0);
begin
dut : component CrossBarSwitch
  generic map (
    NUM_PORTS => PORTS,
    DATA_WIDTH => WIDTH)
  port map (
    inputs => sig_inputs,
    selects => sig_selects,
    outputs => sig_outputs);
process is
begin
  for i in 0 to PORTS-1 loop
    sig_inputs(i) <= x"000";
    sig_selects(i) <= "000";
  end loop;
    -- Connect input 3 to output 0
    sig_inputs(3) <= x"FAF";
    sig_selects(0) <= std_logic_vector(to_unsigned(3, 3));

    -- Connect input 0 to output 2
    sig_inputs(0) <= x"FFF";
    sig_selects(2) <= std_logic_vector(to_unsigned(0, 3));

    -- Connect input 4 to output 1
    sig_inputs(4) <= x"FBB";
    sig_selects(1) <= std_logic_vector(to_unsigned(4, 3));
  wait for 100 ns;
    sig_inputs(3) <= x"0AF";

    -- Connect input 0 to output 2
    sig_inputs(0) <= x"0FF";

    -- Connect input 4 to output 1
    sig_inputs(4) <= x"0BB";
  wait for 100 ns;

        report "Simulation finished!";
        wait;
end process;
end architecture arch;
