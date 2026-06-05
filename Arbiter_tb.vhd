library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.mesh_lut_pkg.all;
use work.Utils.all;

entity Arbiter_tb is
end entity Arbiter_tb;

architecture sim of Arbiter_tb is

    constant ADDR_WIDTH : integer := ceil_log2(NUM_PORTS);
    constant CLK_PERIOD : time    := 10 ns;

    signal clk        : std_logic := '0';
    signal reset      : std_logic := '0';
    signal requests   : slv_array_t(NUM_PORTS-1 downto 0)(ADDR_WIDTH-1 downto 0) := (others => (others => '0'));
    signal credit_ins : std_logic_vector(NUM_PORTS-1 downto 0) := (others => '0');
    signal valid      : std_logic_vector(NUM_PORTS-1 downto 0) := (others => '0');
    signal grants     : std_logic_vector(NUM_PORTS-1 downto 0);
    signal write_req  : std_logic_vector(NUM_PORTS-1 downto 0);

    signal sim_done   : boolean := false;

begin

    -- Instantiate UUT
    uut: entity work.Arbiter(arch)
        port map (
            clk        => clk,
            reset      => reset,
            requests   => requests,
            credit_ins => credit_ins,
            valid      => valid,
            grants     => grants,
            write_req  => write_req
        );

    -- Clock Generation
    clk_process : process
    begin
        while not sim_done loop
            clk <= '0'; wait for CLK_PERIOD / 2;
            clk <= '1'; wait for CLK_PERIOD / 2;
        end loop;
        wait;
    end process;

    -- Stimulus Generation
    stim_process : process
    begin
        -- Initial Reset Setup
        reset <= '1';
        valid <= (others => '0');
        credit_ins <= (others => '0');
        wait for CLK_PERIOD * 3;
        
        wait until falling_edge(clk);
        reset <= '0';
        wait for CLK_PERIOD;

        ------------------------------------------------------------------------
        -- TEST CASE 1: Perfect Parallel Routing (No Contention)
        -- Every port targets a unique destination matching its own ID.
        ------------------------------------------------------------------------
        if NUM_PORTS >= 4 then
            report "TC1: Executing Parallel Routing Scenario..." severity note;
            credit_ins <= (others => '1'); -- All destinations healthy
            
            for i in 0 to 3 loop
                requests(i) <= std_logic_vector(to_unsigned(i, ADDR_WIDTH));
                valid(i)    <= '1';
            end loop;
            
            wait for CLK_PERIOD; -- Step to next clock cycle to evaluate outputs
            
            -- Every port should get a grant, and every destination should get a write_req
            assert (grants(3 downto 0) = "1111") 
                report "Error TC1: Parallel grants failed!" severity error;
            assert (write_req(3 downto 0) = "1111") 
                report "Error TC1: Parallel write requests failed!" severity error;
                
            -- Teardown
            valid <= (others => '0');
            wait for CLK_PERIOD;
        end if;

        ------------------------------------------------------------------------
        -- TEST CASE 2: Dual Matrix Contention (Independent Clashes)
        -- Ports 0 & 1 contest for Destination 2 (Port 0 wins)
        -- Ports 2 & 3 contest for Destination 0 (Port 2 wins)
        ------------------------------------------------------------------------
        if NUM_PORTS >= 4 then
            report "TC2: Executing Dual Matrix Contention..." severity note;
            credit_ins <= (others => '1');
            
            requests(0) <= std_logic_vector(to_unsigned(2, ADDR_WIDTH)); -- Dest 2
            requests(1) <= std_logic_vector(to_unsigned(2, ADDR_WIDTH)); -- Dest 2 (clash)
            requests(2) <= std_logic_vector(to_unsigned(0, ADDR_WIDTH)); -- Dest 0
            requests(3) <= std_logic_vector(to_unsigned(0, ADDR_WIDTH)); -- Dest 0 (clash)
            
            valid(3 downto 0) <= "1111";
            wait for CLK_PERIOD;
            
            -- Expected Grants: Port 0 and Port 2 win due to fixed lower-index priority
            assert (grants(3 downto 0) = "0101") 
                report "Error TC2: Grants misallocated during matrix contention!" severity error;
                
            -- Expected Write Requests: Dest 0 (from Port 2) and Dest 2 (from Port 0)
            assert (write_req(2) = '1' and write_req(0) = '1' and write_req(1) = '0' and write_req(3) = '0')
                report "Error TC2: Write requests misallocated during matrix contention!" severity error;

            valid <= (others => '0');
            wait for CLK_PERIOD;
        end if;

        ------------------------------------------------------------------------
        -- TEST CASE 3: All-to-One Hotspot Thrashing
        -- Every port simultaneously demands Destination 1. Only Port 0 should win.
        ------------------------------------------------------------------------
        if NUM_PORTS >= 4 then
            report "TC3: Executing Hotspot Thrashing..." severity note;
            credit_ins <= (others => '1');
            
            for i in 0 to 3 loop
                requests(i) <= std_logic_vector(to_unsigned(1, ADDR_WIDTH)); -- All to Dest 1
                valid(i)    <= '1';
            end loop;
            wait for CLK_PERIOD;
            
            -- Only Port 0 gets the grant
            assert (grants(3 downto 0) = "0001") 
                report "Error TC3: Grant priority failure during thrashing!" severity error;
            -- Only Destination 1 should show a write request
            assert (write_req(1) = '1' and write_req(0) = '0' and write_req(2) = '0')
                report "Error TC3: Destination write request multiplied or missed!" severity error;

            valid <= (others => '0');
            wait for CLK_PERIOD;
        end if;

        -- End Simulation
        report "Advanced Simulation Completed Successfully!" severity note;
        sim_done <= true;
        wait;
    end process;

end architecture sim;
