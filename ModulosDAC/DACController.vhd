----------------------------------------------------------------------------------
-- Company: Universidad Rey Juan Carlos
-- Engineer: Jorge Flores y Javier Gomez
-- 
-- Create Date: 10.11.2026 15:29:46
-- Design Name: 
-- Module Name: DACController - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: DACController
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

entity DACController is Port ( 
    CLK100 : in STD_LOGIC; -- Entrada del reloj de 100 MHz
    nRST : in STD_LOGIC; -- Entrada de reset asincrono
    START : in STD_LOGIC; -- Entrada de orden de arranque
    DATA1 : in STD_LOGIC_VECTOR (11 downto 0); -- Entrada del dato de 12 bits
    DONE : out STD_LOGIC; -- Salida que indica cuando ha finalizado la transmision
    D1 : out STD_LOGIC; -- Salidas hacia el Pmod DAC2
    nSYNC : out STD_LOGIC;
    CLK_OUT : out STD_LOGIC
    );
end DACController;

architecture Behavioral of DACController is

-- Decalaracion de entradas y salidas de los 3 modulos
component Prescaler Port ( 
    nRST : in STD_LOGIC;
    CLK100 : in STD_LOGIC;
    clkDiv : out STD_LOGIC
    );
end component;

component FSM Port (
    START : in STD_LOGIC;
    nRST : in STD_LOGIC;
    clkDiv : in STD_LOGIC;
    nSYNC : out STD_LOGIC;
    DONE : out STD_LOGIC;
    LoadData : out STD_LOGIC;
    enShift : out STD_LOGIC
    );
end component;

component ShiftRegister Port (
    DATA1 : in STD_LOGIC_VECTOR (11 downto 0);
    LoadData : in STD_LOGIC;
    enShift : in STD_LOGIC;
    clkDiv : in STD_LOGIC;
    D1 : out STD_LOGIC
    );
end component;

-- Señales o cables internos que interconectan las señales entre modulos 
signal cable_clkDiv : STD_LOGIC; -- Transporta el reloj de 25 MHz desde el prescaler hasta la FSM y el ShiftRegister
signal cable_LoadData : STD_LOGIC; -- Transporta la señal de cargar el dato de la FSM a ShiftRegister
signal cable_enShift : STD_LOGIC; -- Transporta la señal de desplazar el dato de la FSM a ShiftRegister

begin
    InstanciacionPrescaler : Prescaler Port map ( -- Instanciacion del modulo con las entradas y salidas y los cables internos 
        nRST => nRST,
        CLK100 => CLK100,
        clkDiv => cable_clkDiv); -- De salida a cable interno
        
    InstanciacionFSM : FSM Port map (
        START => START,
        nRST => nRST,
        nSYNC => nSYNC,
        DONE => DONE,
        enShift => cable_enShift, -- De salida a cable interno
        LoadData => cable_LoadData, -- De salida a cable interno
        clkDiv => cable_clkDiv); -- De cable interno a entrada
        
    InstanciacionShiftRegister : ShiftRegister Port map (
        DATA1 => DATA1,
        LoadData => cable_LoadData, -- De cable interno a entrada
        enShift => cable_enShift, -- De cable interno a entrada
        clkDiv => cable_clkDiv, -- De cable interno a entrada
        D1 => D1);        
    
    CLK_OUT <= cable_clkDiv; -- -- De cable interno a salida directa a Pmod DAC2 

end Behavioral;
