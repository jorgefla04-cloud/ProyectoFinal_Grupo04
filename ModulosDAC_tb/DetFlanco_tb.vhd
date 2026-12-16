----------------------------------------------------------------------------------
-- Company: Universidad Rey Juan Carlos
-- Engineer: Jorge Flores y Javier Gomez
-- 
-- Create Date: 21.11.2026 16:16:17
-- Design Name: 
-- Module Name: DetFlanco_tb - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: tb de DetFlanco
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

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity DetFlanco_tb is
--  Port ( );
end DetFlanco_tb;

architecture Behavioral of DetFlanco_tb is

component DetFlanco is Port ( -- Declaracion de entradas y salidas de DetFlanco
    clk100 : in STD_LOGIC;
    nRST : in STD_LOGIC;
    DONE : in STD_LOGIC;
    enCnt : out STD_LOGIC
    );
end component;

-- Señales internas del tb que estimularan las entradas del modulo. Entradas inicializadas a 0 para no tener estados 'U' al empezar
signal clk100 : STD_LOGIC := '0';
signal nRST : STD_LOGIC := '0';
signal DONE : STD_LOGIC := '0';
signal enCnt : STD_LOGIC;

constant TCLK100 : time := 5 ns;

begin
    UUT : DetFlanco port map (
    clk100 => clk100,
    nRST => nRST,
    DONE => DONE,
    enCnt => enCnt
    );
    
    ProcesoCLK : process
    begin
        clk100 <= '0';
        wait for TCLK100 / 2;
        clk100 <= '1';
        wait for TCLK100 / 2;
    end process;
    
    ProcesoDetFlanco : process
    begin
        nRST <= '0'; -- Activamos reset y ponemos a 0 DONE 30 ns
        DONE <= '0';
        wait for 30 ns;
        
        nRST <= '1'; -- Desactivamos reset en 20 ns
        wait for 20 ns;

        DONE <= '1'; -- Ponemos DONE a 1 durante 60 ns
        wait for 60 ns; 

        DONE <= '0'; -- Ponemos DONE a 0 durante 40 ns
        wait for 40 ns;

        DONE <= '1'; -- Ponemos DONE a 1 durante 50 ns
        wait for 50 ns;

        DONE <= '0'; -- Ponemos DONE a 1 durante 30 ns
        wait for 30 ns;
        wait;
    end process;

end Behavioral;
