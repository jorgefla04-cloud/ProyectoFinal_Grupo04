----------------------------------------------------------------------------------
-- Company: Universidad Rey Juan Carlos
-- Engineer: Jorge Flores y Javier Gomez
-- 
-- Create Date: 27.11.2026 15:34:54
-- Design Name: 
-- Module Name: AddrCtrl_ADC - Behavioral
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

entity AddrCtrl_ADC is port (
    clk200 : in STD_LOGIC; -- Relojn de 200 MHz
    nRST : in STD_LOGIC; -- Reset negado
    DRDY : in STD_LOGIC; -- Señal de data ready
    axi_start : in STD_LOGIC; -- Disparo inicial de 1 ciclo
    START : out STD_LOGIC; -- Pulso registrado de arramque hacia ADCController
    addr_wr : out STD_LOGIC_VECTOR (13 downto 0); -- Direccion de escritura de 14 bits hacia RAM_ADC
    cont_mode : in  STD_LOGIC := '0'; -- '0': captura 16384 muestras y para; '1': continuo
    capture_done : out STD_LOGIC         -- '1' al terminar de llenar las 16384 muestras
    );
end AddrCtrl_ADC;

architecture Behavioral of AddrCtrl_ADC is

component DetFlanco_ADC is port ( -- Declaracion de entradas y salidas del submodulo DetFlanco_ADC
    clk200 : in  STD_LOGIC;
    nRST : in  STD_LOGIC;
    DRDY : in  STD_LOGIC;
    enCnt : out STD_LOGIC
    );
end component;

component Counter_ADC is port (  -- Declaracion de entradas y salidas del submodulo Counter_ADC
    clk200 : in  STD_LOGIC;
    nRST : in  STD_LOGIC;
    enCnt : in  STD_LOGIC;
    addr_wr : out STD_LOGIC_VECTOR (13 downto 0);
    full : out STD_LOGIC;
    clear : in  STD_LOGIC
    );
end component;

component Register_Ctrl_ADC is port ( -- Declaracion de entradas y salidas del submodulo Register_Ctrl_ADC
    clk200 : in  STD_LOGIC;
    nRST : in  STD_LOGIC;
    enCnt : in  STD_LOGIC;
    START : out STD_LOGIC
    );
end component;

-- Cables internos para interconectar submodulos entre si
signal cable_enCnt : STD_LOGIC; -- Pulso de 5ns generado al subir DRDY
signal cable_start : STD_LOGIC; -- Salida de la puerta OR que dispara cada conversion
signal cable_full  : STD_LOGIC;

begin
    -- Re-dispara automaticamente solo si no se ha llenado la RAM (o si cont_mode = '1')
    cable_start  <= (cable_enCnt and (cont_mode or (not cable_full))) or axi_start;
    capture_done <= cable_full; 
        
    InstDetFlanco_ADC : DetFlanco_ADC -- Instanciacion de señales internas y puertos externos de submodulos
        port map (
            clk200 => clk200,
            nRST => nRST,
            DRDY => DRDY,
            enCnt => cable_enCnt
        );

    InstCounter_ADC : Counter_ADC
        port map (
            clk200 => clk200,
            nRST => nRST,
            enCnt => cable_enCnt,
            addr_wr => addr_wr,
            full => cable_full,
            clear => axi_start
        );

    InstRegister_Ctrl_ADC : Register_Ctrl_ADC
        port map (
            clk200 => clk200,
            nRST => nRST,
            enCnt => cable_start,
            START => START
        );

end Behavioral;
