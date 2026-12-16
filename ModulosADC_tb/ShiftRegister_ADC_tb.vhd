----------------------------------------------------------------------------------
-- Company: Universidad Rey Juan CArlos
-- Engineer: Jorge Flores y Javier Gomez
-- 
-- Create Date: 26.11.2026 17:24:25
-- Design Name: 
-- Module Name: ShiftRegister_ADC_tb - Behavioral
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

entity ShiftRegister_ADC_tb is
--  Port ( );
end ShiftRegister_ADC_tb;

architecture Behavioral of ShiftRegister_ADC_tb is

component ShiftRegister_ADC is Port ( -- Declaracion de entradas y salidas de ShiftRegister_ADC
    clk200 : in STD_LOGIC;
    nRST : in STD_LOGIC;
    sclk_rise : in STD_LOGIC;
    shift_en : in STD_LOGIC;
    SDATA : in STD_LOGIC;
    data_out : out STD_LOGIC_VECTOR (11 downto 0);
    bit_cnt : out integer range 0 to 16
    );
end component;

-- Señales de estimulo y de salida a observar en la simulacion
signal clk200 : STD_LOGIC := '0';
signal nRST : STD_LOGIC := '0';
signal sclk_rise : STD_LOGIC := '0';
signal shift_en : STD_LOGIC := '0';
signal SDATA : STD_LOGIC := '0';
signal data_out : STD_LOGIC_VECTOR (11 downto 0);
signal bit_cnt : integer range 0 to 16;

constant TCLK : time := 5 ns; -- Constante del periodo de un ciclo de reloj para 200 MHz
constant TRAMA1 : STD_LOGIC_VECTOR (15 downto 0) := "000" & "101001011100" & "0"; -- Dato esperado 0xA5C
constant TRAMA2 : STD_LOGIC_VECTOR (15 downto 0) := "000" & "111100001111" & "0"; -- Dato esperado 0xF0F

begin
    UUT : ShiftRegister_ADC port map ( -- Instanciacion de señales internas y puertos externos
        clk200 => clk200,
        nRST => nRST,
        sclk_rise => sclk_rise,
        shift_en => shift_en,
        SDATA => SDATA,
        data_out => data_out,
        bit_cnt => bit_cnt
        );
    
    ProcesoCLK : process -- Proceso de reloj para 200 MHz
    begin
        clk200 <= '0';
        wait for TCLK/2; -- Semiciclo de 2.5 ns para nivel bajo
        clk200 <= '1';
        wait for TCLK/2; -- Semiciclo de 2.5 ns para nivel alto
    end process;
    
    ProcesoShiftRegister_ADC : process
        procedure enviar_bit_spi(constant valor_bit : in STD_LOGIC) is -- Procedimiento que simula el envio de 1 bit del Pmod Ad1 cada 50 ns
        begin
            SDATA <= valor_bit; -- El ADC coloca el bit en la linea SDATA
            sclk_rise <= '0';
            wait for 9 * TCLK; -- Espera 9 ciclos (45 ns)
            sclk_rise <= '1'; -- Pulso de subida de SCLK durante 1 ciclo 
            wait for 1 * TCLK;
            sclk_rise <= '0';
        end procedure;
        
        begin
            nRST <= '0'; -- Se habilita el reset durante 4 ciclos de reloj y se deshabilita el enable y el SDATA
            shift_en <= '0';
            SdATA <= '0';
            wait for 4 * TCLK;
            
            nRST <= '1'; -- Se deshabilita el reset 
            wait for 4 * TCLK;
            
            shift_en <= '1'; -- Se habilita el enable y se envia la TRAMA1 (bit 15 al 0)
            for i in 15 downto 0 loop
                enviar_bit_spi(TRAMA1(i));
            end loop;
            wait for 2 * TCLK;
            
            shift_en <= '0'; -- Se deshabilita el enable durante 50 ns
            wait for 10 * TCLK;
            
            shift_en <= '1'; -- Se habilita el enable y se envia la TRAMA2 (bit 15 al 0)
            for i in 15 downto 0 loop
                enviar_bit_spi(TRAMA2(i));
            end loop;
            wait for 2 * TCLK; 
            
            shift_en <= '0'; -- Se deshabilita el enable durante 50 ns
            wait for 10 * TCLK;
            
            wait;
        end process;
            
end Behavioral;
