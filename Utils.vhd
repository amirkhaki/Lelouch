library ieee;
use ieee.std_logic_1164.all;
package Utils is
type slv_array_t is array (natural range <>) of std_logic_vector; -- VHDL-2008+
function ceil_log2(X : positive) return natural;
end package;

package body Utils is
function ceil_log2(X : positive) return natural is
    variable ret : natural := 0;
    variable temp : positive := 1;
begin
    while temp < X loop
        ret := ret + 1;
        temp := temp * 2;
    end loop;
    return ret;
end function;
end;
