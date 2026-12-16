----------------------------------------------------------------------------------
-- Company: Universidad Rey Juan Carlos
-- Engineer:  Jorge Flores y Javier Gomez
-- 
-- Create Date: 28.10.2026 18:04:05
-- Design Name: 
-- Module Name: ShiftRegister_tb - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: tb de shiftRegister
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

entity ShiftRegister_tb is
--  Port ( );
end ShiftRegister_tb;

architecture Behavioral of ShiftRegister_tb is -- Declaracion de entradas y salidas de ShiftRegister

Component ShiftRegister
    Port (
        DATA1 : in STD_LOGIC_VECTOR (11 downto 0);
        LoadData : in STD_LOGIC;
        enShift : in STD_LOGIC;
        clkDiv : in STD_LOGIC;
        D1 : out STD_LOGIC
        );
end component;

-- Señales internas del tb que estimularan las entradas del modulo. Entradas inicializadas a 0 para no tener estados 'U' al empezar
signal DATA1 : std_logic_vector (11 downto 0):= (others => '0');
signal LoadData : std_logic := '0';
signal enShift : std_logic := '0';
signal clkDiv : std_logic := '0';
signal D1 : std_logic;

constant TclkDiv : time := 40ns; -- Constante del periodo de ciclo de 40 ns de clkDiv (25 MHz)

begin
    UUT : ShiftRegister Port map (  -- Instanciacion de puertos a señales del tb
        DATA1 => DATA1,
        LoadData => LoadData,
        enShift => enShift,
        clkDiv => clkDiv,
        D1 => D1);
        
    ProcesoCLKDiv : process -- Proceso del reloj de clkDiv (25MHz)
    begin
        clkDiv <= '0';
        wait for TclkDiv/2; -- Semiciclo de 20 ns a nivel bajo
        clkDiv <= '1';
        wait for TclkDiv/2; -- Semiciclo de 20 ns a nivel alto
    end process;
    
    ShiftRegisterProcess : process
    begin
        wait for 100ns; 
        
        wait for TclkDiv; -- Tras 140 ns 
        
        DATA1 <= x"A5B"; -- Se carga un dato manualmente en DATA1 que corresponde a 1010 0101 1010
        
        LoadData <= '1'; -- Se activa la señal de control para captar el DATA1 durante un TClkDiv
        enShift <= '1'; -- Activa el desplazamiento a la izquierda

        wait for TclkDiv;
        
        LoadData <= '0'; -- Se vuelve a 0
        
        wait for 16 * TclkDiv; -- Durante 16 ciclos de reloj de clkDiv
        
        enShift <= '0'; -- Lo devuelve a 0
        
        wait for 4 * TclkDiv; -- Espera 4 ciclos de clkDiv
        
        wait;
    end process;
            
end Behavioral;
