----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 10.11.2026 17:02:49
-- Design Name: 
-- Module Name: Register_ctrl_tb - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity Register_ctrl_tb is
end Register_ctrl_tb;

architecture Behavioral of Register_ctrl_tb is
    component Register_ctrl is
        Port ( 
            clk100 : in  STD_LOGIC;
            nRST   : in  STD_LOGIC;
            enCnt  : in  STD_LOGIC;
            START  : out STD_LOGIC
        );
    end component;

    signal clk100 : STD_LOGIC := '0';
    signal nRST   : STD_LOGIC := '0';
    signal enCnt  : STD_LOGIC := '0';
    signal START  : STD_LOGIC;

    constant clk_period : time := 5 ns;
begin
    UUT: Register_ctrl port map (clk100 => clk100, nRST => nRST, enCnt => enCnt, START => START);

    clk_process: process
    begin
        clk100 <= '0'; wait for clk_period/2;
        clk100 <= '1'; wait for clk_period/2;
    end process;

    stim_proc: process
    begin
        nRST  <= '0';
        enCnt <= '0';
        wait for 30 ns;

        nRST <= '1';
        wait for 20 ns;

        -- Enviar pulso enCnt de 10 ns (1 ciclo de clk100)
        enCnt <= '1';
        wait for clk_period;
        enCnt <= '0';

        wait for 100 ns;
        assert false report "Simulacion de Register_Ctrl completada." severity failure;
        wait;

        wait;
    end process;
end Behavioral;
