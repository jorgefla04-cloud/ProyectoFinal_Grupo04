----------------------------------------------------------------------------------
-- Company: Universidad Rey Juan Carlos
-- Engineer: Jorge Flores y Javier Gomez
-- 
-- Create Date: 28.10.2026 15:23:29
-- Design Name: 
-- Module Name: ShiftRegister - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: Proceso de shiftregister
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

entity ShiftRegister is Port ( 
    DATA1 : in STD_LOGIC_VECTOR (11 downto 0); -- Entrada de 12 bits con la muestra que se quiere convertir a analogica
    LoadData : in STD_LOGIC; -- Entrada que es una señal de control que procede de la FSM que ordena capturar DATA1
    enShift : in STD_LOGIC; -- Entrada que es una señal de habilitacion que procede de la FSM y permite el desplazamiento bit a bit
    clkDiv : in STD_LOGIC; -- Entrada que procede del Prescaler y pertenece al reloj de 25MHz (40 ns por ciclo)
    D1 : out STD_LOGIC -- Salida hacia el pin de datos de Pmod DA2
    ); 
end ShiftRegister;

architecture Behavioral of ShiftRegister is

signal shiftreg : STD_LOGIC_VECTOR(15 downto 0); -- SSeñal que almacena la trama entera del dato (0000 + 12 bits)

begin
    process(clkDiv)
    begin
        if clkDiv'event and clkDiv = '1' then -- Si hay un flanco de subida del reloj nde 25MHz
            if LoadData = '1' then -- Si esta activa la señal para capturar DATA1
                shiftreg <= "0000" & DATA1; -- Guarda el valor de DATA1 junto a 0000 a la izquierda (MSB)
            elsif enShift = '1' then -- Si no captura DATA 1 y la habilitacion de desplazamiento esta activa
                shiftreg <= shiftreg(14 downto 0) & '0'; -- Desplaza el dato entero una posicion a la izquierda e introduce un 0 en el LSB
            end if;
        end if;
    end process;
    
    D1 <= shiftreg(15); -- Asigna a D1 el MSB de la señal de shifreg

end Behavioral;
