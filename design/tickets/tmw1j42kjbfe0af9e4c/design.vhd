library ieee;
use ieee.std_logic_1164.all;

entity jk_ff is
    port (
        clk   : in  std_logic;
        rst   : in  std_logic;
        j     : in  std_logic;
        k     : in  std_logic;
        q     : out std_logic;
        q_bar : out std_logic
    );
end entity jk_ff;

architecture behavioral of jk_ff is
    signal q_int : std_logic := '0';
begin
    process(clk, rst)
    begin
        if rst = '1' then
            q_int <= '0';
        elsif rising_edge(clk) then
            if (j = '0' and k = '0') then
                q_int <= q_int;
            elsif (j = '0' and k = '1') then
                q_int <= '0';
            elsif (j = '1' and k = '0') then
                q_int <= '1';
            elsif (j = '1' and k = '1') then
                q_int <= not q_int;
            end if;
        end if;
    end process;

    q     <= q_int;
    q_bar <= not q_int;
end architecture behavioral;


library ieee;
use ieee.std_logic_1164.all;

entity and2_gate is
    port (
        a : in  std_logic;
        b : in  std_logic;
        y : out std_logic
    );
end entity and2_gate;

architecture dataflow of and2_gate is
begin
    y <= a and b;
end architecture dataflow;


library ieee;
use ieee.std_logic_1164.all;

entity or2_gate is
    port (
        a : in  std_logic;
        b : in  std_logic;
        y : out std_logic
    );
end entity or2_gate;

architecture dataflow of or2_gate is
begin
    y <= a or b;
end architecture dataflow;


library ieee;
use ieee.std_logic_1164.all;

entity dut is
    port (
        clk : in  std_logic;
        rst : in  std_logic;
        q   : out std_logic_vector(3 downto 0)
    );
end entity dut;

architecture structural of dut is
    signal q_int     : std_logic_vector(3 downto 0);
    signal q_bar_int : std_logic_vector(3 downto 0);
    
    signal high_sig  : std_logic;
    
    signal t1        : std_logic;
    signal t2        : std_logic;
    signal a2        : std_logic;
    signal a3        : std_logic;
    signal t3        : std_logic;
begin

    high_sig <= '1';

    -- Gate 1: AND gate for T1 = Q0 AND Q3_bar
    and1_inst : entity work.and2_gate
        port map (
            a => q_int(0),
            b => q_bar_int(3),
            y => t1
        );

    -- Gate 2: AND gate for T2 = Q0 AND Q1
    and2_inst : entity work.and2_gate
        port map (
            a => q_int(0),
            b => q_int(1),
            y => t2
        );

    -- Gate 3: AND gate for A2 = Q2 AND T2 (Q2 AND Q1 AND Q0)
    and3_inst : entity work.and2_gate
        port map (
            a => q_int(2),
            b => t2,
            y => a2
        );

    -- Gate 4: AND gate for A3 = Q3 AND Q0
    and4_inst : entity work.and2_gate
        port map (
            a => q_int(3),
            b => q_int(0),
            y => a3
        );

    -- Gate 5: OR gate for T3 = A2 OR A3
    or1_inst : entity work.or2_gate
        port map (
            a => a2,
            b => a3,
            y => t3
        );

    -- Flip-Flop 0 (LSB)
    ff0 : entity work.jk_ff
        port map (
            clk   => clk,
            rst   => rst,
            j     => high_sig,
            k     => high_sig,
            q     => q_int(0),
            q_bar => q_bar_int(0)
        );

    -- Flip-Flop 1
    ff1 : entity work.jk_ff
        port map (
            clk   => clk,
            rst   => rst,
            j     => t1,
            k     => t1,
            q     => q_int(1),
            q_bar => q_bar_int(1)
        );

    -- Flip-Flop 2
    ff2 : entity work.jk_ff
        port map (
            clk   => clk,
            rst   => rst,
            j     => t2,
            k     => t2,
            q     => q_int(2),
            q_bar => q_bar_int(2)
        );

    -- Flip-Flop 3 (MSB)
    ff3 : entity work.jk_ff
        port map (
            clk   => clk,
            rst   => rst,
            j     => t3,
            k     => t3,
            q     => q_int(3),
            q_bar => q_bar_int(3)
        );

    q <= q_int;

end architecture structural;
