----------------------------------------------------------------------------------
-- Company: Universidad Rey Juan CArlos
-- Engineer: Jorge Flores y Javier Gomez 
-- 
-- Create Date: 27.11.2026 12:13:57
-- Design Name: 
-- Module Name: RAM_ADC_tb - Behavioral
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

entity RAM_ADC_tb is
--  Port ( );
end RAM_ADC_tb;

architecture Behavioral of RAM_ADC_tb is

component RAM_ADC is port ( -- Declaracion de entradas y salidas de RAM_ADC
    clk200 : in STD_LOGIC; -- Reloj de 200 MHz
    we : in STD_LOGIC; -- Enable de escritura
    addr_wr : in STD_LOGIC_VECTOR (13 downto 0); -- Direccion de escritura
    din : in STD_LOGIC_VECTOR (11 downto 0); -- Dato entrante de 12 bits desde DATA_OUT del Pmod DA1
    addr_rd : in STD_LOGIC_VECTOR (13 downto 0); -- Direccion de lectura
    dout : out STD_LOGIC_VECTOR (11 downto 0) -- Data leido de 12 bits
    );
end component;

-- Señales internas para estimular entradas
signal clk200 : STD_LOGIC := '0';
signal we : STD_LOGIC := '0';
signal addr_wr : STD_LOGIC_VECTOR (13 downto 0) := (others => '0');
signal din : STD_LOGIC_VECTOR (11 downto 0) := (others => '0');
signal addr_rd : STD_LOGIC_VECTOR (13 downto 0) := (others => '0');

-- Señales internas para ver las salidas en la simulacion
signal dout : STD_LOGIC_VECTOR (11 downto 0);

constant TCLK : time := 5 ns; -- Constante dell periodo de un ciclo de reloj para 200 MHz

begin
    UUT : RAM_ADC port map ( -- Instanciacion entre señales internas y puerto externos
        clk200 => clk200,
        we => we,
        addr_wr => addr_wr,
        din => din,
        addr_rd => addr_rd,
        dout => dout
        );
        
    ProcesoCLK : process
    begin
        clk200 <= '0';
        wait for TCLK/2; -- Semiciclo de 2.5 ns para nivel bajo
        clk200 <= '1';
        wait for TCLK/2; --Semiciclo de 2.5 ns para nivel alto
    end process;
    
    ProcesoRAM : process
    begin
        we <= '0'; -- Deshabilitacion de enable de escritua y inicializacion de todas las demas entradas menos el reloj y se espera 20 ns
        addr_wr <= (others => '0');
        din <= (others => '0');
        addr_rd <= (others => '0');
        wait for 4 * TCLK;

        addr_wr <= std_logic_vector(to_unsigned(0, 14)); -- Se escribe una muestra en la direccion 0 simulando pulsos DRDY de 10 ns y asi en todas las de abajo
        din <= x"111";
        we <= '1';
        wait for 2 * TCLK;
        we <= '0';
        wait for 2 * TCLK;

        addr_wr <= std_logic_vector(to_unsigned(1, 14));
        din <= x"A5C";
        we <= '1';
        wait for 2 * TCLK;
        we <= '0';
        wait for 2 * TCLK;

        addr_wr <= std_logic_vector(to_unsigned(2, 14));
        din <= x"CD3";
        we <= '1';
        wait for 2 * TCLK;
        we <= '0';
        wait for 2 * TCLK;

        addr_wr <= std_logic_vector(to_unsigned(100, 14));
        din <= x"FFF";
        we <= '1';
        wait for 2 * TCLK;
        we <= '0';
        wait for 2 * TCLK;

        din <= x"999"; -- Se comprueba que al no estar habilitado el enable no escribe el dato

        wait for 4 * TCLK;

        addr_rd <= std_logic_vector(to_unsigned(0, 14));   -- Se lee cada muestra. Debe sacar 111
        wait for 4 * TCLK;

        addr_rd <= std_logic_vector(to_unsigned(1, 14));   -- Debe sacar a5c
        wait for 4 * TCLK;

        addr_rd <= std_logic_vector(to_unsigned(2, 14));   -- Debe sacar cd3
        wait for 4 * TCLK;

        addr_rd <= std_logic_vector(to_unsigned(100, 14)); -- Debe sacar fff (no 999)
        wait for 4 * TCLK;

        addr_rd <= std_logic_vector(to_unsigned(5, 14));   -- Direccion no escrita: debe sacar 000
        wait for 4 * TCLK;

        wait;
    end process;

end Behavioral;
