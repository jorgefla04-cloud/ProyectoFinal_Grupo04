----------------------------------------------------------------------------------
-- Company: Universidad Rey Juan Carlos
-- Engineer: Jorge Flores y Javier Gomez
-- 
-- Create Date: 26.11.2026 15:40:52
-- Design Name: 
-- Module Name: Prescaler_ADC - Behavioral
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

entity Prescaler_ADC is Port (
    clk200 : in STD_LOGIC; -- Reloj de 200 MHz
    nRST : in STD_LOGIC; -- Reset negado
    en_sclk : in STD_LOGIC; -- Habilitacion desde la FSM
    SCLK : out STD_LOGIC; -- Reloj de 20 MHz
    sclk_rise : out STD_LOGIC -- Pulso de 1 ciclo en el flanco de subida de SCLK
    );
end Prescaler_ADC;

architecture Behavioral of Prescaler_ADC is

signal cnt      : integer range 0 to 9 := 0; -- Cuenta de 0 a 9 (division entre 10)
signal sclk_int : STD_LOGIC := '1'; -- En reposo SCLK esta a '1'
    
begin
    process (clk200, nRST)
    begin
        if nRST = '0' then -- Si el reset esta activado, señales en reposo y el pulso de 1 ciclo a 0. 
            cnt       <= 0;
            sclk_int  <= '1';
            sclk_rise <= '0';
        elsif clk200'event and clk200 = '1' then -- Si ocurre un flanco de subida el pulso de 1 ciclo a 0 tambien 
            sclk_rise <= '0'; 

            if en_sclk = '1' then -- Si el enable de sclk se pone a 1
                if cnt = 4 then -- Si cnt vale 2, sclk_int baja a 0 hasta los 3 siguientes ciclos
                    sclk_int <= '0';
                    cnt      <= cnt + 1;
                elsif cnt = 9 then -- Si cnt vale 5, sclk_int sube a 1 hasta los siguientes 3 ciclos y sclk_rise sube a 1 para que se pueda leer SDATA
                    sclk_int  <= '1';
                    sclk_rise <= '1'; 
                    cnt       <= 0; -- Se reinicia cnt a 0
                else
                    cnt <= cnt + 1; -- Buvle de ir sumando 1 a cnt
                end if;
            else
                -- Cuando la FSM no esta en SHIFTING, SCLK se mantiene parado a '1'
                cnt      <= 0;
                sclk_int <= '1';
            end if;
        end if;
    end process;

    SCLK <= sclk_int; -- Se otorga el valor de la señal interna al puerto externo.

end Behavioral;    


