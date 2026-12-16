----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 26.11.2026 16:28:12
-- Design Name: 
-- Module Name: ShiftRegister_ADC - Behavioral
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

entity ShiftRegister_ADC is port (
    clk200 : in STD_LOGIC; -- Reloj de 200 MHz
    nRST : in STD_LOGIC; -- Reset negado
    sclk_rise : in STD_LOGIC; -- Pulso de un ciclo de 200 MHz
    shift_en : in STD_LOGIC; -- Habilitacion del desplazamiento
    SDATA : in STD_LOGIC; -- Bit serie entrante desde el ADC
    data_out : out STD_LOGIC_VECTOR (11 downto 0); -- Muestra digital final de 12 bits
    bit_cnt : out integer range 0 to 16-- Contador de bits desplazados (para que la FSM sepa cuando acaba)
    );
end ShiftRegister_ADC;

architecture Behavioral of ShiftRegister_ADC is

signal shift_reg : STD_LOGIC_VECTOR (15 downto 0) := (others => '0'); -- Señal de 16 bits donde se van desplazando los bits que llegan por SDATA
signal data_reg : STD_LOGIC_VECTOR (11 downto 0) := (others => '0'); -- Registro de 12 bits que guarda la muestra
signal cnt_bits : integer range 0 to 16 := 0; -- Contador interno de bits capturados en la trama actual (0 a 16)

begin
    process(clk200, nRST)
    begin
        if nRST = '0' then -- Si el reset esta habilitado, se limpian los registros y contadores
            shift_reg <= (others => '0');
            data_reg <= (others => '0');
            cnt_bits <= 0;
        elsif clk200'event and clk200 = '1' then -- Si hay un flanco de subida del ciclo de reloj de 200 MHz
            if shift_en = '1' then -- Si el enable de shift esta activado
                if sclk_rise = '1' then -- Si hay un flanco de subida de SCLK
                    if cnt_bits < 16 then -- Si el contador de bits es menor de 16 
                        shift_reg <= shift_reg(14 downto 0) & SDATA; -- Desplaza a la izquierda (MSB entra primero) e inserta SDATA por el LSB
                        cnt_bits <= cnt_bits +1;
                    end if;
                end if;
                
                if cnt_bits = 16 then -- Cuando cnt_bits llega a 16 bits se extraen los 12 bits utiles
                    data_reg <= shift_reg(12 downto 1);
                end if;
             else -- Enable deshabilitado, se prepara para la siguiente trama 
                cnt_bits <= 0 ; 
                shift_reg <= (others => '0'); 
            end if;
        end if;
    end process;
    
    data_out <= data_reg;
    bit_cnt <= cnt_bits; -- Se le asignan las señales internas hacia los puertos de salida
        

end Behavioral;
