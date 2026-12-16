----------------------------------------------------------------------------------
-- Company: Universidad Rey Juan Carlos
-- Engineer: 
-- 
-- Create Date: 21.11.2026 17:03:01
-- Design Name: 
-- Module Name: Counter_tb - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: tb del counter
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

entity Counter_tb is
--  Port ( );
end Counter_tb;

architecture Behavioral of Counter_tb is

component Counter is -- Declaracion de entradas y salidas de Counter
    Port ( 
        clk100  : in  STD_LOGIC;
        nRST    : in  STD_LOGIC;
        enCnt   : in  STD_LOGIC;
        addr_rd : out STD_LOGIC_VECTOR (13 downto 0)
    );
end component;

-- Señales internas del tb que estimularan las entradas del modulo. Entradas inicializadas a 0 para no tener estados 'U' al empezar
signal clk100  : STD_LOGIC := '0';
signal nRST    : STD_LOGIC := '0';
signal enCnt   : STD_LOGIC := '0';
signal addr_rd : STD_LOGIC_VECTOR (13 downto 0);

constant TCLK100 : time := 5 ns; -- Constante del periodo de reloj de 100 Mhz

begin

    UUT: Counter port map ( -- Instanciacion de señales y puertos externos
        clk100  => clk100,
        nRST    => nRST,
        enCnt   => enCnt,
        addr_rd => addr_rd
    );

    PtocesoCLK : process -- Proceso de ciclo de reloj de 100MHz
    begin
        clk100 <= '0';
        wait for TCLK100/2; -- Semiciclo de 5 ns de bajo nivel
        clk100 <= '1';
        wait for TCLK100/2; -- Semiciclo de 5 ns de balto nivel
    end process;
        
    ProcesoCounter: process -- Proceso del contador
    begin
        nRST  <= '0'; -- Se activa el reset y se deja a 0 encnt durante 30 ns
        enCnt <= '0';
        wait for 30 ns;
        
        nRST <= '1'; -- Se desactiva el reset durante 2 ciclos de reloj
        wait until clk100'event and  clk100 = '1'; 
        wait until clk100'event and  clk100 = '1'; 

        for i in 1 to 4 loop -- Se crea un bucle de 4 muestras 
            enCnt <= '1'; -- Se genera un pulso y se espera 1 ciclo de reloj
            wait until clk100'event and  clk100 = '1'; 
            enCnt <= '0'; -- Baja a 0 el pulso y espera 2 ciclos de reloj, esto durante 4 veces
            wait until clk100'event and  clk100 = '1'; 
            wait until clk100'event and  clk100 = '1'; 
        end loop;

        nRST <= '0'; -- Activa el reset durante 20 ns
        wait for 20 ns;
        nRST <= '1'; -- Desactiva el reset
        wait for 25 ns;

        wait;
    end process;

end Behavioral;
