library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.utils.all;                     -- for ceil_log2

package mesh_lut_pkg is
  constant X_SIZE      : positive := 4;
  constant Y_SIZE      : positive := 4;
  constant NUM_ROUTERS : positive := X_SIZE * Y_SIZE;
  constant NUM_PORTS   : positive := 5;
  constant DATA_WIDTH  : positive := 12;

  subtype coord_x_t is integer range 0 to X_SIZE-1;
  subtype coord_y_t is integer range 0 to Y_SIZE-1;

  -- Deferred constants (initialised in package body)
  constant X_IS_POW2 : boolean;
  constant X_LOG2    : integer;

  type x_lut_t is array (0 to NUM_ROUTERS-1) of coord_x_t;
  type y_lut_t is array (0 to NUM_ROUTERS-1) of coord_y_t;

  constant X_LUT : x_lut_t;
  constant Y_LUT : y_lut_t;

  function get_x(id : integer) return coord_x_t;
  function get_y(id : integer) return coord_y_t;
end package mesh_lut_pkg;

package body mesh_lut_pkg is
  -- Helper function (must be defined before use in constants)
  function is_power_of_two(x : positive) return boolean is
    variable temp : integer := x;
  begin
    if x = 1 then
      return true;
    end if;
    while temp > 1 loop
      if temp mod 2 /= 0 then
        return false;
      end if;
      temp := temp / 2;
    end loop;
    return true;
  end function;

  -- Now assign deferred constants
  constant X_IS_POW2 : boolean := is_power_of_two(X_SIZE);
  constant X_LOG2    : integer := ceil_log2(X_SIZE);  -- from utils_pkg

  -- LUT initialisation functions
  function init_x_lut return x_lut_t is
    variable lut : x_lut_t;
  begin
    for id in 0 to NUM_ROUTERS-1 loop
      lut(id) := id mod X_SIZE;
    end loop;
    return lut;
  end function;

  function init_y_lut return y_lut_t is
    variable lut : y_lut_t;
  begin
    for id in 0 to NUM_ROUTERS-1 loop
      lut(id) := id / X_SIZE;
    end loop;
    return lut;
  end function;

  constant X_LUT : x_lut_t := init_x_lut;
  constant Y_LUT : y_lut_t := init_y_lut;

  function get_x(id : integer) return coord_x_t is
  begin
    if X_IS_POW2 then
      return id mod X_SIZE;             -- becomes AND for power‑of‑two
    else
      return X_LUT(id);
    end if;
  end function;

  function get_y(id : integer) return coord_y_t is
  begin
    if X_IS_POW2 then
      return id / X_SIZE;               -- becomes shift for power‑of‑two
    else
      return Y_LUT(id);
    end if;
  end function;
end package body mesh_lut_pkg;
