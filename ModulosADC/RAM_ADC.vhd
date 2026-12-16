----------------------------------------------------------------------------------
-- Company: Universidad Rey Juan CArlos
-- Engineer: Jorge Flores y Javier Gomez
-- 
-- Create Date: 27.11.2026 12:03:50
-- Design Name: 
-- Module Name: RAM_ADC - Behavioral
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
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity RAM_ADC is port ( 
    clk200 : in STD_LOGIC; -- Reloj de 200 MHz
    we : in STD_LOGIC; -- Enable de escritura
    addr_wr : in STD_LOGIC_VECTOR (13 downto 0); -- Direccion de escritura
    din : in STD_LOGIC_VECTOR (11 downto 0); -- Dato entrante de 12 bits desde DATA_OUT del Pmod DA1
    addr_rd : in STD_LOGIC_VECTOR (13 downto 0); -- Direccion de lectura
    dout : out STD_LOGIC_VECTOR (11 downto 0) -- Data leido de 12 bits
    );
end RAM_ADC;

architecture Behavioral of RAM_ADC is

type ram_type is array (0 to 16383) of STD_LOGIC_VECTOR (11 downto 0); -- Se define 16k direcciones de 12 bits cada dato
signal ram : ram_type := (others => (others => '0')); -- Se declara la memoria interna inicializada a 0

begin
    process(clk200)
    begin   
        if clk200'event and clk200 = '1' then -- Si hay un flanco de subida
            if we = '1' then -- Si el enable de escritura esta activado
                ram(to_integer(unsigned(addr_wr))) <= din; -- Se guarda la muestra en addr_wr
            end if;
            
            dout <= ram(to_integer(unsigned(addr_rd))); --- En cada flanco de reloj sacamos el contenido de addr_rd
        end if;
    end process;

end Behavioral;
