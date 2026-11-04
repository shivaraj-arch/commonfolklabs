library ieee;
use ieee.std_logic_1164.all;

entity dut is
    port (
        clk   : in  std_logic;
        reset : in  std_logic;
        q     : out std_logic_vector(3 downto 0)
    );
end entity dut;

architecture rtl of dut is
    signal j : std_logic_vector(3 downto 0);
    signal k : std_logic_vector(3 downto 0);
    signal q_int : std_logic_vector(3 downto 0);
begin

    -- Combinational logic for JK inputs of a 4-bit synchronous decade counter (0 to 9)
    -- Q3 = MSB (Bit 3), Q0 = LSB (Bit 0)
    -- J0 = 1, K0 = 1
    -- J1 = Q3' * Q0, K1 = Q0
    -- J2 = Q1 * Q0, K2 = Q1 * Q0
    -- J3 = Q2 * Q1 * Q0, K3 = Q0
    
    j(0) <= '1';
    k(0) <= '1';

    j(1) <= (not q_int(3)) and q_int(0);
    k(1) <= q_int(0);

    j(2) <= q_int(1) and q_int(0);
    k(2) <= q_int(1) and q_int(0);

    j(3) <= q_int(2) and q_int(1) and q_int(0);
    k(3) <= q_int(0);

    -- 4 JK Flip-Flops implementation with synchronous reset
    process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                q_int <= "0000";
            else
                -- FF 0
                if j(0) = '1' and k(0) = '1' then
                    q_int(0) <= not q_int(0);
                elsif j(0) = '1' and k(0) = '0' then
                    q_int(0) <= '1';
                elsif j(0) = '0' and k(0) = '1' then
                    q_int(0) <= '0';
                end if;

                -- FF 1
                if j(1) = '1' and k(1) = '1' then
                    q_int(1) <= not q_int(1);
                elsif j(1) = '1' and k(1) = '0' then
                    q_int(1) <= '1';
                elsif j(1) = '0' and k(1) = '1' then
                    q_int(1) <= '0';
                end if;

                -- FF 2
                if j(2) = '1' and k(2) = '1' then
                    q_int(2) <= not q_int(2);
                elsif j(2) = '1' and k(2) = '0' then
                    q_int(2) <= '1';
                elsif j(2) = '0' and k(2) = '1' then
                    q_int(2) <= '0';
                end if;

                -- FF 3
                if j(3) = '1' and k(3) = '1' then
                    q_int(3) <= not q_int(3);
                elsif j(3) = '1' and k(3) = '0' then
                    q_int(3) <= '1';
                elsif j(3) = '0' and k(3) = '1' then
                    q_int(3) <= '0';
                end if;
            end if;
        end if;
    end process;

    q <= q_int;

end architecture rtl;
