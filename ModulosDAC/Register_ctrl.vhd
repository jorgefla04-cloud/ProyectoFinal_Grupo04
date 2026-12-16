----------------------------------------------------------------------------------
-- Company: Universidad Rey Juan CArlos
-- Engineer: Jorge Flores y Javier Gomez
-- 
-- Create Date: 10.11.2026 16:56:10
-- Design Name: 
-- Module Name: Register_ctrl - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: Register_ctrl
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

entity Register_Ctrl is Port ( 
    clk100 : in  STD_LOGIC; -- Entrada de reloj de 100 MHz
    nRST   : in  STD_LOGIC; -- Entrada de reset negado
    enCnt  : in  STD_LOGIC; -- Entrada del pulso de salida de detFlanco
    START  : out STD_LOGIC -- Salida como un pulso de arranque que va directo a la FSM
    );
end Register_Ctrl;

architecture Behavioral of Register_Ctrl is
    -- 11 bits a 200 MHz (T = 5 ns) mantienen START a '1' durante 55 ns (> 40 ns de clkDiv)
    signal pulso : STD_LOGIC_VECTOR(10 downto 0) := (others => '0');
begin
    process(clk100, nRST)
    begin
        if nRST = '0' then -- Si se activa el reset, el pulso vale 0
            pulso <= (others => '0'); -- Limpia los 11 bits a 0
        elsif clk100'event and clk100 = '1' then -- Si hay un flanco de subida,
            pulso <= pulso(9 downto 0) & enCnt; -- Desplaza 1 posicion a la izquierda e introduce el valor actual de enCnt
        end if;
    end process;

    START <= '1' when pulso /= "00000000000" else '0'; -- Puerta OR combinacional de 11 entradas: START permanece a 1 mientras  que quede algun 1 dentro del registro
end Behavioral;