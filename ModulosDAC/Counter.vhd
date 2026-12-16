----------------------------------------------------------------------------------
-- Company: Universidad Rey Juan Carlos
-- Engineer: Jorge Flores y Javier Gomez
-- 
-- Create Date: 10.11.2026 16:54:17
-- Design Name: 
-- Module Name: Counter - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: Counter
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

entity Counter is Port ( 
    clk100  : in  STD_LOGIC; -- Entrada de ciclo de reloj
    nRST    : in  STD_LOGIC; -- Entrada de reset negado
    enCnt   : in  STD_LOGIC; -- Pulso generado por el detflanco
    addr_rd : out STD_LOGIC_VECTOR (13 downto 0) -- Salida de la direccion de lectura de 14 bits conectada a la RAM
    );
end Counter;

architecture Behavioral of Counter is
    signal addr : unsigned(13 downto 0) := (others => '0'); -- Señal interna de la direccion para poder usarla en el proceos
begin
    process(clk100, nRST)
    begin
        if nRST = '0' then -- Si el reset esta actiuvado
            addr <= (others => '0'); -- Pone todos los bits de la direccion a 0
        elsif clk100'event and clk100 = '1' then -- Si hay un flanco de subida
            if enCnt = '1' then -- Si hay un pulso en la entrada 
                addr <= addr + 1; -- Incrementa en 1 el valor de almacenado
            end if;
        end if;
    end process;

    addr_rd <= std_logic_vector(addr); -- Asignacion de la señal interna y la salida real
end Behavioral;