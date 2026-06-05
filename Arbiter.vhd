library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.mesh_lut_pkg.all;
use work.Utils.all;

entity Arbiter is

  port (
    clk, reset : in std_logic;

    requests   : in  slv_array_t(NUM_PORTS-1 downto 0)(ceil_log2(NUM_PORTS)-1 downto 0);
    credit_ins : in  std_logic_vector(NUM_PORTS-1 downto 0);
    valid      : in  std_logic_vector(NUM_PORTS-1 downto 0);
    grants     : out std_logic_vector(NUM_PORTS-1 downto 0);
    write_req  : out std_logic_vector(NUM_PORTS-1 downto 0));

end entity Arbiter;

architecture arch of Arbiter is
  signal g_reg, g_next, w_reg, w_next : std_logic_vector(NUM_PORTS-1 downto 0);
begin  -- architecture arch
  process (clk, reset) is
  begin  -- process
    if reset = '1' then
      g_reg <= (others => '0');
      w_reg <= (others => '0');
    elsif clk'event and clk = '1' then  -- rising clock edge
      g_reg <= g_next;
      w_reg <= w_next;
    end if;
  end process;
  process (credit_ins, requests, valid) is
    variable prio : std_logic;
  begin  -- process
    g_next <= (others => '0');
    w_next <= (others => '0');
    for i in 0 to NUM_PORTS-1 loop
      if valid(i) = '1' and credit_ins(to_integer(unsigned(requests(i)))) = '1' then
        prio := '0';
        for j in 1 to i loop
          if valid(j-1) = '1' and requests(i) = requests(j-1) then
            prio := '1';
          end if;
        end loop;  -- j
        g_next(i) <= not prio;
        if prio = '0' then
          w_next(to_integer(unsigned(requests(i)))) <= '1';
        end if;
      end if;
    end loop;  -- i
  end process;
  grants    <= g_reg;
  write_req <= w_reg;

end architecture arch;
