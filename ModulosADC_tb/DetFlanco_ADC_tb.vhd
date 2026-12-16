----------------------------------------------------------------------------------
-- Company: Universidad Rey Juan CArlos
-- Engineer: Jorge Flores y Javier Gomez
-- 
-- Create Date: 27.11.2026 13:20:51
-- Design Name: 
-- Module Name: DetFlanco_ADC_tb - Behavioral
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

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity DetFlanco_ADC_tb is
--  Port ( );
end DetFlanco_ADC_tb;

architecture Behavioral of DetFlanco_ADC_tb is
component DetFlanco_ADC is port ( -- Declaracion de entradas y salidas de DetFlanco_ADC
    clk200 : in STD_LOGIC;
    nRST : in STD_LOGIC;
    DRDY : in STD_LOGIC;
    enCnt : out STD_LOGIC
    );
end component;

-- Señales internas para estimular entradas
signal clk200 : STD_LOGIC := '0';
signal DRDY : STD_LOGIC := '0';
signal nRST : STD_LOGIC := '0';

-- Señal interna para ver la salida en la simulacion
signal enCnt : STD_LOGIC;

constant TCLK : time := 5ns; -- Constante de periodo de un ciclo de reloj para 200 MHz

begin
    UUT : DetFlanco_ADC port map (
        clk200 => clk200,
        nRST => nRST,
        enCnt => enCnt,
        DRDY => DRDY
        );
        
    ProcesoCLK : process -- Proceso del reloj de 200 MHz
    begin
        clk200 <= '0';
        wait for TCLK/2; -- Semiciclo de 2.5 ns para nivel bajo
        clk200 <= '1';
        wait for TCLK/2; -- Semiciclo de 2.5 ns para nivel alto
    end process;
    
    ProcesoDetFlanco : process
    begin
        nRST <= '0'; -- Se habilita el reset y DRDY a 0 (en reposo)
        DRDY <= '0';
        wait for 4 * TCLK;
        
        nRST <= '1'; -- Se dehabilita el reset
        wait for 4 * TCLK;
        
        DRDY <= '1'; -- Se habilita el primer pulso de 25 ns (5 ciclos de 200 MHz)
        wait for 5 * TCLK;
        DRDY <= '0'; -- Se deshabilita
        
        wait for 4 * TCLK; -- Se espera 4 ciclos 
        
        wait;
    end process;

end Behavioral;
