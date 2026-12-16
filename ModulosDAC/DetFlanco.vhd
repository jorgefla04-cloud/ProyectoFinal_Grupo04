----------------------------------------------------------------------------------
-- Company: Universida Rey Juan CArlos
-- Engineer: Jorge Flores y Javier Gomez
-- 
-- Create Date: 10.11.2026 16:52:53
-- Design Name: 
-- Module Name: DetFlanco - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: DetFlanco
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

entity DetFlanco is Port ( 
    clk100 : in  STD_LOGIC; -- Entrada de reloj de clk100
    nRST   : in  STD_LOGIC; -- Entrada de reset negado
    DONE   : in  STD_LOGIC; -- Entrada de done que proviene daccontroller 
    enCnt  : out STD_LOGIC -- Salida de pulso de un ciclo
    );
end DetFlanco;

architecture Behavioral of DetFlanco is
    signal q1, q2 : STD_LOGIC := '0'; -- Señales para salidas de los biestables tipo d
begin
    process(clk100, nRST)
    begin
        if nRST = '0' then -- si se activa el reset las salidas de los biestables se ponen a 0
            q1 <= '1';
            q2 <= '1';
        elsif clk100'event and clk100 = '1' then -- Si hay un flanco de subida
            q1 <= DONE; -- La salida de q1 sera igual a done
            q2 <= q1; -- Y la salida del segundo biestable sera igual a la salida del primero
        end if;
    end process;
    
    enCnt <= q1 and (not q2); -- Puerta AND que genera un unico pulso = pulso de reloj debido al retraso del segundo biestable
end Behavioral;
