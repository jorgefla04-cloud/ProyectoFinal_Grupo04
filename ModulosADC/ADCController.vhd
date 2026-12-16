----------------------------------------------------------------------------------
-- Company: Universidad Rey Juan Carlos
-- Engineer: Jorge Flores y Javier Gomez
-- 
-- Create Date: 27.11.2026 11:02:49
-- Design Name: 
-- Module Name: ADCController - Behavioral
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

entity ADCController is port (
    clk200 : in STD_LOGIC; -- Reloj de 200 MHZ
    nRST : in STD_LOGIC; -- Reset negado
    START : in STD_LOGIC; -- Disparo de inicio de conversion
    SDATA : in STD_LOGIC; -- Linea de datos entrante desde Pmod AD1
    CS : out STD_LOGIC; -- Chip Select 
    SCLK : out STD_LOGIC; -- Reloj de 20 MHz
    DRDY : out STD_LOGIC; -- Data Ready 
    DATA_OUT : out STD_LOGIC_VECTOR (11 downto 0)
    );
    
end ADCController;

architecture Behavioral of ADCController is

component Prescaler_ADC is port ( -- Declaracion del subbloque Prescaler_ADC
    clk200 : in STD_LOGIC;
    nRST : in STD_LOGIC;
    en_sclk : in STD_LOGIC;
    SCLK : out STD_LOGIC;
    sclk_rise : out STD_LOGIC
    );
end component;

component FSM_ADC is port ( -- Declaracion del subbloque FSM_ADC
    clk200 : in STD_LOGIC;
    nRST : in STD_LOGIC;
    START : in STD_LOGIC;
    bit_cnt : in integer range 0 to 16;
    CS : out STD_LOGIC;
    en_sclk : out STD_LOGIC;
    shift_en : out STD_LOGIC;
    DRDY : out STD_LOGIC
    );
end component;

component ShiftRegister_ADC is port ( -- Declaracion del subbloque ShiftRegister_ADC
    clk200 : in  STD_LOGIC;
    nRST : in  STD_LOGIC;
    sclk_rise : in  STD_LOGIC;
    shift_en : in  STD_LOGIC;
    SDATA : in STD_LOGIC;
    data_out : out STD_LOGIC_VECTOR (11 downto 0);
    bit_cnt : out integer range 0 to 16   
    );
end component;

-- Cables internos que unen los tres subbloques entre si
signal cable_en_sclk : STD_LOGIC;
signal cable_sclk_rise : STD_LOGIC;
signal cable_bit_cnt : integer range 0 to 16;
signal cable_shift_en : STD_LOGIC;

begin
    InstPrescaler : Prescaler_ADC port map ( -- Instancia del prescaler 
        clk200 => clk200,
        nRST => nRST,
        en_sclk => cable_en_sclk, -- De salida de Prescaler al cable interno
        SCLK => SCLK,
        sclk_rise => cable_sclk_rise -- De salida de Prescaler a cable interno
        );
        
    InstShiftRegister : ShiftRegister_ADC port map ( -- Instanciacion del shiftregister
        clk200 => clk200,
        nRST => nRST,
        sclk_rise => cable_sclk_rise, -- De cable interno a entrada ShiftRegister
        shift_en => cable_shift_en, -- De salida de ShiftRegister a cable interno
        SDATA => SDATA, 
        data_out => data_out,
        bit_cnt => cable_bit_cnt -- De salida de ShiftRegister a cable interno
        );
    InstFSM : FSM_ADC port map ( -- Instanciacion de la FSM
        clk200 => clk200,
        nRST => nRST,
        START => START,
        bit_cnt => cable_bit_cnt, -- De cable interno a entrada de FSM
        CS => CS, 
        en_sclk => cable_en_sclk, -- De cable interno a salida de FSM
        shift_en => cable_shift_en, -- De cable interno a salida de FSM
        DRDY => DRDY
        );
        
end Behavioral;
