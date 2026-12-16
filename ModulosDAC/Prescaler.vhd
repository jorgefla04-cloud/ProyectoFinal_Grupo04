----------------------------------------------------------------------------------
-- Company: Universidad Rey Juan Carlos
-- Engineer: Jorge Flores y Javier Gomez
-- 
-- Create Date: 28.10.2026 15:15:04
-- Design Name: 
-- Module Name: Prescaler - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: Prescaler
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
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity Prescaler is Port (
    nRST : in STD_LOGIC; -- Entrada de nRST
    CLK100 : in STD_LOGIC; -- Entrada de 200MHz, T = 5 ns por ciclo
    clkDiv : out STD_LOGIC -- Salida de 25MHz, T = 40 ns por ciclo
    ); 
end Prescaler;

architecture Behavioral of Prescaler is

constant FactorDiv : integer := 8; -- Constante de factor de division entre 8. 

signal contadorciclos : integer range 0 to (FactorDIv / 2) - 1 := 0; -- Señal que cuenta el numero de ciclos
signal nuevoclk : STD_LOGIC := '0'; -- Señal que almacena el estado actual del reloj

begin
process(clk100, nRST)
    begin
        if nRST = '0' then -- Si nRST es 0, señales a 0
            contadorciclos <= 0;
            nuevoclk <= '0';
        elsif clk100'event and clk100 = '1' then -- Si hay un flanco de subida de clk200
            if contadorciclos = (FactorDiv / 2) - 1 then -- Si el contador de ciclos vale 1
                contadorciclos <= 0; -- La vuelve a 0
                nuevoclk <= not nuevoclk; -- Toggle. logra los 2 ns por semiciclo
            else
                contadorciclos <= contadorciclos + 1; -- Si el contadorciclos vale 0 le suma 1.
            end if;
        end if;
    end process;
    
clkDiv <= nuevoclk; -- Asigna la señal interna al puerto de salida


end Behavioral;
