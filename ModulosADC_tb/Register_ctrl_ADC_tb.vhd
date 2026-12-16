----------------------------------------------------------------------------------
-- Company: Universidad Rey Juan Carlos
-- Engineer: Jorge Flores y Javier Gomez
-- 
-- Create Date: 27.11.2026 13:50:49
-- Design Name: 
-- Module Name: Register_ctrl_ADC_tb - Behavioral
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

entity Register_ctrl_ADC_tb is
--  Port ( );
end Register_ctrl_ADC_tb;

architecture Behavioral of Register_ctrl_ADC_tb is
component Register_ctrl_ADC is port (
    clk200 : in  STD_LOGIC; -- Entrada de reloj de 100 MHz
    nRST   : in  STD_LOGIC; -- Entrada de reset negado
    enCnt  : in  STD_LOGIC; -- Entrada del pulso de salida de detFlanco
    START  : out STD_LOGIC -- Salida como un pulso de arranque que va directo a la FSM
    );
end component;

signal clk200 : STD_LOGIC := '0';
signal nRST : STD_LOGIC := '0';
signal enCnt : STD_LOGIC := '0';

signal START : STD_LOGIC;

constant TCLK  : time := 5 ns; 

begin
    UUT : Register_ctrl_ADC port map (
        clk200 => clk200,
        nRST => nRST,
        enCnt => enCnt,
        START => START
        );
        
    ProcesoCLK : process -- Proceso del reloj de 200 MHz
    begin
        clk200 <= '0';
        wait for TCLK/2; -- Semiciclo de 2.5 ns para nivel bajo
        clk200 <= '1';
        wait for TCLK/2; -- Semiciclo de 2.5 ns para nivel alto
    end process;
    
    ProcesoRegister : process
    begin
        nRST  <= '0'; -- Activa reset y deshabilita el enable`por 4 ciclos de reloj
        enCnt <= '0';
        wait for 4 * TCLK;

        nRST <= '1'; -- Se desactiva el reset por 3 ciclos de reloj
        wait for 3 * TCLK;

        enCnt <= '1'; -- Le lleha un pulso de un ciclo de reloj
        wait for TCLK;
        enCnt <= '0';
        wait for 4 * TCLK; -- Lo desactiva por 4 pulsos de reloj

        enCnt <= '1'; -- Aqui se comprueba que aunque el encnt este a 1 si el reset esta activado no saca un puso
        nRST  <= '0';
        wait for 2 * TCLK;
        enCnt <= '0';
        nRST  <= '1';
        wait for 3 * TCLK;

        wait;
    end process;

end Behavioral;
