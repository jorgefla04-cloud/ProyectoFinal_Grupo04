----------------------------------------------------------------------------------
-- Company: Universidad Rey Juan CArlos
-- Engineer: Jorge Flores y Javier Gomez
-- 
-- Create Date: 26.11.2026 15:59:11
-- Design Name: 
-- Module Name: Prescaler_ADC_tb - Behavioral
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

entity Prescaler_ADC_tb is -- Vacia
--  Port ( );
end Prescaler_ADC_tb;

architecture Behavioral of Prescaler_ADC_tb is -- Declaracion de entradas y salidas d Prescaler_ADC
component Prescaler_ADC is Port (
    clk200 : in STD_LOGIC;
    nRST : in STD_LOGIC;
    en_sclk : in STD_LOGIC;
    SCLK : out STD_LOGIC;
    sclk_rise : out STD_LOGIC
    );
end component;

signal clk200 : STD_LOGIC := '0';
signal nRST : STD_LOGIC := '0';
signal en_sclk : STD_LOGIC := '0';
signal SCLK : STD_LOGIC;
signal sclk_rise : STD_LOGIC;

constant TCLK : time := 5 ns; -- Periodo de un ciclo de reloj de 200MHz

begin
    UUT : Prescaler_ADC port map ( -- Instanciacion de señales internas y puertos externos
        clk200 => clk200,
        nRST => nRST,
        en_sclk => en_sclk,
        SCLK => SCLK,
        sclk_rise => sclk_rise
        );
    
    ProcesoCLK : process
    begin
        clk200 <= '0';
        wait for TCLK/2; -- Semiciclo de 5 ns / 2 para nivel bajo
        clk200 <= '1';
        wait for TCLK/2; -- Semiciclo de 5 ns / 2 para nivel alto
    end process;
    
    ProcesoPrescaler_ADC : process
    begin
        nRST <= '0'; -- Se activa el reset inicialmente y se deshabilita el enable de sclk por 3 ciclos de reloj (15 ns)
        en_sclk <= '0';
        wait for 3 * TCLK;
        
        nRST <= '1'; -- Se desactiva el reset por 10 ciclos de reloj (50 ns)
        wait for 10 * TCLK;
        
        en_sclk <= '1'; -- Se habilita el enable durante 60 ns (pulsos de 20MHz cada 50 ns)
        wait for 60 ns;
        
        en_sclk <= '0'; -- Se deshabilita el enable y SCKL se pone a 1 y sclk_rise a 0
        wait for 40 ns;
        
        en_sclk <= '1'; -- se habilita el enable 
        wait for 120 ns;
        
        nRST <= '0'; -- Se prueba el reset a mitad del funcionamiento
        wait for 2 * TCLK;

        nRST <= '1'; -- Se deshabilita el reset de nuevo
        wait for 35 ns; -- Esperamos 7 ciclos (25 ns en '1' + 10 ns en '0', SCLK estara a '0')
        
        en_sclk <= '0'; -- Probamos deshabilitar en_sclk justo cuando SCLK esta en nivel bajo ('0')
        wait for 2 * TCLK;
   
        wait for 40 ns;
        wait;
    end process;

end Behavioral;
