----------------------------------------------------------------------------------
-- Company: Universidad Rey Juan Carlos
-- Engineer: Jorge Flores y Javier Gomez
-- 
-- Create Date: 28.10.2026 17:48:41
-- Design Name: 
-- Module Name: FSM_tb - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: tb de la FSM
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

entity FSM_tb is
--  Port ( );
end FSM_tb;

architecture Behavioral of FSM_tb is

Component FSm is -- Decalaracion de entradas y salidas de la fsm
    Port ( START : in STD_LOGIC;
           nRST : in STD_LOGIC;
           clkDiv : in STD_LOGIC;
           DONE : out STD_LOGIC;
           LoadData : out STD_LOGIC;
           enShift : out STD_LOGIC;
           nSYNC : out STD_LOGIC
           );
end component;

-- Señales internas del tb que estimularan las entradas del modulo. Entradas inicializadas a 0 para no tener estados 'U' al empezar
signal START  : STD_LOGIC := '0';
signal nRST   : STD_LOGIC := '0';
signal clkDiv : STD_LOGIC := '0';
signal DONE     : STD_LOGIC;
signal LoadData : STD_LOGIC;
signal enShift  : STD_LOGIC;
signal nSYNC    : STD_LOGIC;

constant TclkDiv : time := 40 ns; -- Periodo de 40 ns de ciclo del reloj de 25MHz

begin
    UUT : FSM Port Map ( -- Instanciacion de puertos a señales del tb
        START    => START,
        nRST     => nRST,
        clkDiv   => clkDiv,
        DONE     => DONE,
        LoadData => LoadData,
        enShift  => enShift,
        nSYNC    => nSYNC
        );
        
    ProcesoCLKDiv : process -- Proceso del reloj de clkdiv
    begin
        clkDiv <= '0';
        wait for TCLKDiv / 2; -- 20 ns para nivel bajo
        clkDiv <= '1';
        wait for TCLKDiv / 2; -- 20 ns para nivel alto
    end process;

    ProcesoFSM : process -- Proceso de la FSM
    begin
       -- 1. Reset inicial
        nRST  <= '0';
        START <= '0';
        wait for 2 * TclkDiv;

        nRST <= '1';
        wait for 2 * TclkDiv;

        -- 2. PRIMERA CONVERSIÓN: pulso START de 1 ciclo de clkDiv (40 ns)
        START <= '1';
        wait for TclkDiv;
        START <= '0';

        -- Esperar los 16 ciclos de ShiftOut + 1 ciclo de SyncData + 1 ciclo en IDLE
        wait for 18 * TclkDiv;

        -- 3. SEGUNDA CONVERSIÓN CONSECUTIVA: nuevo pulso START
        START <= '1';
        wait for TclkDiv;
        START <= '0';

        wait for 18 * TclkDiv;

        -- 4. TERCERA CONVERSIÓN: START mantenido a '1' varios ciclos
        -- Comprueba que SyncData espera a START='0' antes de volver a IDLE
        START <= '1';
        wait for 20 * TclkDiv; -- Acaba los 16 bits y se queda esperando en SyncData
        START <= '0';          -- Al bajar START, pasa a IDLE en el siguiente flanco
        wait for 3 * TclkDiv;

        assert false report "Simulacion de la FSM (3 conversiones) completada." severity failure;
        wait;
    end process;
    
end Behavioral;
