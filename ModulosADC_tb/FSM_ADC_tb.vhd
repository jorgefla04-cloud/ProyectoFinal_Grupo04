----------------------------------------------------------------------------------
-- Company: Universidad Rey Juan Carlos
-- Engineer: Jorge Flores y Javier Gomez
-- 
-- Create Date: 27.11.2026 10:36:53
-- Design Name: 
-- Module Name: FSM_ADC_tb - Behavioral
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

entity FSM_ADC_tb is
--  Port ( );
end FSM_ADC_tb;

architecture Behavioral of FSM_ADC_tb is

component FSM_ADC is port ( -- Declaracion de entradas y salidas de FSM_ADC
    clk200 : in STD_LOGIC; -- Reloj de 200 MHz
    nRST : in STD_LOGIC; -- Reset negado
    START : in STD_LOGIC; -- Orden de inicio de conversion
    bit_cnt : in integer range 0 to 16; -- Numero de bits capturados
    CS : out STD_LOGIC; -- Chip Select hacia el Pmod AD1
    en_sclk : out STD_LOGIC; -- Enable del reloj SCLK
    shift_en : out STD_LOGIC; -- Enable de captura de bits (shift register)
    DRDY : out STD_LOGIC -- Data Ready: indica que la muestra de 12 bits es valida
    );
end component;

-- Señales internas para estimular las entradas de la FSM
signal clk200 : STD_LOGIC := '0';
signal nRST : STD_LOGIC := '0';
signal START : STD_LOGIC := '0';
signal bit_cnt : integer range 0 to 16 := 0;

-- Señales internas para observar las salidas de la FSM
signal CS : STD_LOGIC;
signal en_sclk : STD_LOGIC;
signal shift_en : STD_LOGIC;
signal DRDY : STD_LOGIC;

constant TCLK : time := 5 ns; -- Constante del periodo de un ciclo de reloj para 200 MHz

begin
    UUT : FSM_ADC port map ( -- Instanciacion de señales internas y puertos ecternos
        clk200 => clk200,
        nRST => nRST,
        START => START,
        bit_cnt => bit_cnt,
        CS => CS,
        en_sclk => en_sclk,
        shift_en => shift_en,
        DRDY => DRDY
        );
        
    ProcesoCLK : process 
    begin
        clk200 <= '0';
        wait for TCLK/2; -- Semiciclo de 2.5 ns para nivel bajo
        clk200 <= '1';
        wait for TCLK/2; -- Semiciclo de 2.5 ns para nivel alto
    end process;
    
    ProcesoFSM : process
    begin
        -- Estado inicial en reset durante 4 ciclos (20 ns). Se activa el reset se deshabilita el pulso de start y 0 bits capurados
        nRST <= '0';
        START <= '0';
        bit_cnt <= 0;
        wait for 4 * TCLK;
        
        nRST <= '1'; -- Se desactiva el reset durante 4 ciclos
        wait for 4 * TCLK;
        
        START <= '1'; -- Se pone a 1 START para que cambie de estado a FPORCH
        wait for 2 * TCLK;
        START <= '0'; -- Se vuelve a poner a 0
        
        wait for 18 * TCLK; -- Espera 90 ns completos de FPORCH antes de entrar en SHIFTING        
        
        -- Se simula el conteo de los 16 bits que haria ShiftRegister_ADC (1 bit cada 50 ns = 10 ciclos)
        for i in 1 to 16 loop
            wait for 10 * TCLK;
            bit_cnt <= i;
        end loop;
        
        -- Al llegar bit_cnt a 16, la FSM pasa a BPORCH 
        wait for 1 * TCLK;
        bit_cnt <= 0;

        -- Esperamos a que termine BPORCH 10 ns y vuelva a HOLD
        wait for 6 * TCLK;

        -- Se comprueba arranque inmediato si START se queda activo en '1'
        START <= '1';
        wait for 10 * TCLK;
        START <= '0';

        wait;
    end process;
    
end Behavioral;
