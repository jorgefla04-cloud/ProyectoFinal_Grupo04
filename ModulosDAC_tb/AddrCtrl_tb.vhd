----------------------------------------------------------------------------------
-- Company: Universidad Rey Juan Carlos
-- Engineer: Jorge Flores y Javier Gomez
-- 
-- Create Date: 21.11.2026 17:50:13
-- Design Name: 
-- Module Name: AddrCtrl_tb - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: tb de Addtrl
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

entity AddrCtrl_tb is
--  Port ( );
end AddrCtrl_tb;

architecture Behavioral of AddrCtrl_tb is

component AddrCtrl is -- Decalaracion de las entradas y salidas de Addctrl
    Port ( 
        clk100    : in  STD_LOGIC;
        nRST      : in  STD_LOGIC;
        DONE      : in  STD_LOGIC;
        axi_start : in  STD_LOGIC;
        addr_rd   : out STD_LOGIC_VECTOR (13 downto 0);
        START     : out STD_LOGIC
    );
end component;

-- Señales internas del tb que estimularan las entradas del modulo. Entradas inicializadas a 0 para no tener estados 'U' al empezar
signal clk100    : STD_LOGIC := '0';
signal nRST      : STD_LOGIC := '0';
signal DONE      : STD_LOGIC := '0';
signal axi_start : STD_LOGIC := '0';
signal addr_rd   : STD_LOGIC_VECTOR (13 downto 0);
signal START     : STD_LOGIC;

constant TCLK100 : time := 5 ns; -- Periodo de ciclo de reloj de 100 MHz

begin
    UUT: AddrCtrl port map ( -- Instanciacion de señales internas y puertos externos
        clk100    => clk100,
        nRST      => nRST,
        DONE      => DONE,
        axi_start => axi_start,
        addr_rd   => addr_rd,
        START     => START
    );

    ProcesoCLK: process -- Proceso de ciclo de reloj
    begin
        clk100 <= '0';
        wait for TCLK100 / 2; -- Semicilo de 5 ns a nivel bajo
        clk100 <= '1';
        wait for TCLK100 / 2;  -- Semicilo de 5 ns a nivel alto
    end process;

    ProcesoAddrCtrl: process -- Proceso de addrctrl
    begin
        nRST <= '0'; -- Se activa reset y se pone a 0 el DONE y el axi_start y se pera durante 30 ns
        DONE <= '0';
        axi_start <= '0';
        wait for 30 ns;
        
        nRST <= '1'; -- Se desactiva el reset y se espera 2 ciclos de reloj
        wait until clk100'event and clk100 = '1'; 
        wait until clk100'event and clk100 = '1'; 

        axi_start <= '1'; -- Se pone a 1 el axi_start y espera un ciclo de reloj
        wait until clk100'event and clk100 = '1'; 
        axi_start <= '0'; -- Se pone a 0 y se espera 2 ciclos de reloj
        wait until clk100'event and clk100 = '1'; 
        wait until clk100'event and clk100 = '1'; 

        DONE <= '1'; -- Se pone a 1 done y se espera 3 ciclos de reloj
        wait until clk100'event and clk100 = '1'; 
        wait until clk100'event and clk100 = '1';
        wait until clk100'event and clk100 = '1'; 

        DONE <= '0'; -- Se pone a 0 done y se espera 2 ciclos de reloj
        wait until clk100'event and clk100 = '1';
        wait until clk100'event and clk100 = '1'; 

        DONE <= '1'; -- De nuevo
        wait until clk100'event and clk100 = '1'; 
        wait until clk100'event and clk100 = '1'; 
        wait until clk100'event and clk100 = '1'; 
        wait until clk100'event and clk100 = '1'; 

        nRST <= '0'; -- Activa el reset en mitad de conversion
        DONE <= '0';
        wait for 20 ns;
        nRST <= '1';
        wait for 25 ns;

        wait;
    end process;

end Behavioral;
