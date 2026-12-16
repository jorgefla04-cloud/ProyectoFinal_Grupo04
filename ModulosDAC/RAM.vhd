----------------------------------------------------------------------------------
-- Company: Universidad Rey Juan Carlos
-- Engineer: Jorge Flores y Javier Gomez
-- 
-- Create Date: 10.11.2026 15:54:54
-- Design Name: 
-- Module Name: RAM - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: RAM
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

entity RAM is Port ( 
    CLK100   : in  STD_LOGIC; -- Entrada de reloj de 100 MHz
    wr_en    : in  STD_LOGIC; --  Entrada de habilitacion de escribir
    addr_wr  : in  STD_LOGIC_VECTOR (13 downto 0); -- Entrada de la direccion de 14 bits donde se guarda el dato que entra      
    data_in  : in  STD_LOGIC_VECTOR (11 downto 0); -- Entrada de una muestra de 12 bits     
    addr_rd  : in  STD_LOGIC_VECTOR (13 downto 0); -- Entrada de la direccion de 14 bits de la lectura generada por el AddrCtrl     
    data_out : out STD_LOGIC_VECTOR (11 downto 0)); -- Salida de la muestra de 12 bits leida de memoria que alimenta a DATA1
end RAM;

architecture Behavioral of RAM is
    type ramtype is array (0 to 16383) of STD_LOGIC_VECTOR(11 downto 0);-- Vector de 16384 celdas (14 bits), cada una de 12 bits de ancho
    signal ramblock : ramtype := (others => (others => '0')); -- Poner a 0 todos los bits de todas las posiciones al inicio de la simulacion
begin
    process(clk100)
    begin
        if clk100'event and clk100 = '1' then -- Si hay un flanco de subida
            if wr_en = '1' then -- Si esta habilitado el enable de escritura
                ramblock(to_integer(unsigned(addr_wr))) <= data_in; -- Convierte addr_wr de binario sin signo a entero y almacena data_in en esa celda
            end if;
            
            data_out <= ramblock(to_integer(unsigned(addr_rd))); -- En todos los flancos de subida lee el contenido de la posicion apuntada por addr_wr y lo saca por data_out 
        end if;
    end process;

end Behavioral;
