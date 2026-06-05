library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.mesh_lut_pkg.all;

entity RoutingUnit is

  generic (
    ID : integer range 0 to NUM_ROUTERS-1 := 0);

  port (
    dst      : in  integer range 0 to NUM_ROUTERS-1;
    out_port : out integer range 0 to NUM_PORTS-1);

end entity RoutingUnit;

architecture arch of RoutingUnit is

begin  -- architecture arch
  out_port <= 0 when dst = ID else
              1 when get_x(dst) < get_x(ID) else
              3 when get_x(dst) > get_x(ID) else
              2 when get_y(dst) < get_y(ID) else
              4 when get_y(dst) > get_y(ID) else
				  0;

end architecture arch;
