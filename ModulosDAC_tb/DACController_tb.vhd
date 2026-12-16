----------------------------------------------------------------------------------
-- Company: Universidad Rey Juan Carlos 
-- Engineer: Jorge Flores Alvarez
-- 
-- Create Date: 10.11.2026 16:04:11
-- Design Name: 
-- Module Name: DACController_tb - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: tb de DacController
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

entity DACController_tb is
--  Port ( );
end DACController_tb;

architecture Behavioral of DACController_tb is

component DACController Port ( -- Decalaracion de entradas y salidas del DACController
    CLK100 : in STD_LOGIC;
    nRST : in STD_LOGIC;
    START : in STD_LOGIC;
    DATA1 : in STD_LOGIC_VECTOR (11 downto 0);
    DONE : out STD_LOGIC;
    D1 : out STD_LOGIC;
    nSYNC : out STD_LOGIC;
    CLK_OUT : out STD_LOGIC
    );
end component;

-- Señales internas del tb que estimularan las entradas del modulo. Entradas inicializadas a 0 para no tener estados 'U' al empezar
signal CLK100 : STD_LOGIC := '0';
signal nRST : STD_LOGIC := '0';
signal START : STD_LOGIC := '0';
signal DATA1 : STD_LOGIC_VECTOR (11 downto 0) := (others => '0');

signal DONE : STD_LOGIC;
signal D1 : STD_LOGIC;
signal nSYNC : STD_LOGIC;
signal CLK_OUT : STD_LOGIC;
    
constant TCLK100 : time := 5ns;  -- Periodo de 10 ns por ciclo de la señal de reloj de CLK100 
    
begin
    UUT : DACController Port map ( -- Instanciacion de puertos a señales del tb
    CLK100 => CLK100,
    nRST => nRST,
    START => START,
    DATA1 => DATA1,
    DONE => DONE,
    D1 => D1,
    nSYNC => nSYNC,
    CLK_OUT => CLK_OUT
    );
    
    PocresoCLK : process -- Proceso de ciclo de reloj de 10 ns de CLK100
    begin
        CLK100 <= '0';
        wait for TCLK100/2; -- 5 ns a nivel bajo
        CLK100 <= '1';
        wait for TCLK100/2; -- 5 ns a nivel alto
    end process;
    
    ProcesoDACController : process -- Proceso de DACController
    begin
        nRST <= '0'; -- Iniciamos con un reset activado y start desactivado durante 50 ns
        START <= '0';
        wait for 50 ns;
        
        nRST <= '1'; -- Se desactiva el reset durante 100 ns
        wait for 100 ns;
        
        DATA1 <= x"A5A"; -- Se carga un dato 
        START <= '1'; -- Se activa start durante 100 ns
        wait for 100 ns;
        
        START <= '0'; -- Se devuelve a 0 hasta que done vuelve a 1 y espera 200 ns
        wait until DONE = '1';
        wait for 200 ns;
        
        DATA1 <= x"FFF"; -- Se carga otra dato y se vuelve a repetir el proceso anterior cambiando tiempos
        START <= '1';
        wait for 100 ns;
        
        START <= '0';
        wait until DONE = '1';
        
        wait for 100 ns;
        
        wait;
    end process;

end Behavioral;
