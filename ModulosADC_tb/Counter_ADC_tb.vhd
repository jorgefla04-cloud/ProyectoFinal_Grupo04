----------------------------------------------------------------------------------
-- Company: Universidad Rey Juan Carlos 
-- Engineer: Jorge Flores y Javier Gomez
-- 
-- Create Date: 27.11.2026 13:35:58
-- Design Name: 
-- Module Name: Counter_ADC_tb - Behavioral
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

entity Counter_ADC_tb is
--  Port ( );
end Counter_ADC_tb;

architecture Behavioral of Counter_ADC_tb is

component Counter_ADC is port (
    clk200  : in  STD_LOGIC; -- Entrada de ciclo de reloj
    nRST    : in  STD_LOGIC; -- Entrada de reset negado
    enCnt   : in  STD_LOGIC; -- Pulso generado por el detflanco
    clear   : in  STD_LOGIC;                      -- Reinicio sincrono de direccion y flag full (axi_start)
    full    : out STD_LOGIC;                       -- Indica que se han completado las 16384 muestras
    addr_wr : out STD_LOGIC_VECTOR (13 downto 0) -- Salida de la direccion de escritua de 14 bits conectada a la RAM
    );
end component;

-- Señales internas que estimulan las entradas
signal clk200 : STD_LOGIC := '0';
signal nRST : STD_LOGIC := '0';
signal enCnt : STD_LOGIC := '0';
signal clear  : STD_LOGIC := '0';

-- Señales de salida para visualiozarlas en la simulacion
signal addr_wr : STD_LOGIC_VECTOR (13 downto 0);
signal full    : STD_LOGIC;

constant TCLK : time := 5 ns; -- Constante del periodo de un ciclo de reloj para 200 MHz

begin
    UUT : Counter_ADC port map (
        clk200 => clk200,
        nRST => nRST,
        enCnt => enCnt,
        addr_wr => addr_wr,
        clear   => clear,
        full    => full
        );
        
    ProcesoCLK : process -- Proceso del reloj de 200 MHz
    begin
        clk200 <= '0';
        wait for TCLK/2; -- Semiciclo de 2.5 ns para nivel bajo
        clk200 <= '1';
        wait for TCLK/2; -- Semiciclo de 2.5 ns para nivel alto
    end process;
    
    ProcesoCounter : process
    begin
        nRST  <= '0'; -- Se activa el reset y se descativa el enable y se espera 4 ciclos de reloj
        enCnt <= '0';
        clear <= '0';
        wait for 4 * TCLK;

        nRST <= '1'; -- Se desactiva el reset y se espera 3 ciclos de reloj
        wait for 3 * TCLK;

        for i in 1 to 4 loop -- Se simula 4 pulsos de enCnt de 1 ciclo (5 ns) separados entre si
            enCnt <= '1';
            wait for TCLK;
            enCnt <= '0';
            wait for 3 * TCLK;
        end loop;

        nRST <= '0'; -- Comprobacion de reset en mitad de cuenta 
        wait for 2 * TCLK;
        nRST <= '1';
        wait for 3 * TCLK;
        
        enCnt <= '1';
        wait for 16385 * TCLK;
        enCnt <= '0';
        wait for 2 * TCLK;
        
        clear <= '1';
        wait for TCLK;
        clear <= '0';
        wait for 2 * TCLK;

        wait for 20 ns;
        
        wait;
    end process;

end Behavioral;
