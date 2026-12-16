----------------------------------------------------------------------------------
-- Company: Universidad Rey Juan CArlos
-- Engineer: Jorge Flores y Javier Gomez
-- 
-- Create Date: 27.11.2026 13:47:23
-- Design Name: 
-- Module Name: Register_ctrl_ADC - Behavioral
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

entity Register_Ctrl_ADC is
    Port ( 
        clk200 : in  STD_LOGIC; -- Entrada de reloj de 100 MHz
        nRST   : in  STD_LOGIC; -- Entrada de reset negado
        enCnt  : in  STD_LOGIC; -- Entrada del pulso de salida de detFlanco
        START  : out STD_LOGIC -- Salida como un pulso de arranque que va directo a la FSM
    );
end Register_Ctrl_ADC;

architecture Behavioral of Register_Ctrl_ADC is

signal q : STD_LOGIC := '0'; -- Señal interna que representa la salida q del biestable tipo d

begin
    process(clk200, nRST)
    begin
        if nRST = '0' then -- Si se activa el reset la salida q se pone a 0
            q <= '0';
        elsif clk200'event and clk200 = '1' then -- Si hay un flanco de subida la salida q sera el valor del pulso '1'
            q <= enCnt; 
        end if;
    end process;

    START <= q; -- Asignacion fuera del proceso conectada a la salida q con el puerto START
    
end Behavioral;
