----------------------------------------------------------------------------------
-- Company: Universidad Rey Juan Carlos 
-- Engineer: Jorge Flores y Javier Gomez
-- 
-- Create Date: 27.11.2026 10:05:15
-- Design Name: 
-- Module Name: FSM_ADC - Behavioral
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

entity FSM_ADC is port (
    clk200 : in STD_LOGIC; -- Reloj de 200 MHz
    nRST : in STD_LOGIC; -- Reset negado
    START : in STD_LOGIC; -- Orden de inicio de conversion
    bit_cnt : in integer range 0 to 16; -- Numero de bits capturados
    CS : out STD_LOGIC; -- Chip Select hacia el Pmod AD1
    en_sclk : out STD_LOGIC; -- Enable del reloj SCLK
    shift_en : out STD_LOGIC; -- Enable de captura de bits (shift register)
    DRDY : out STD_LOGIC -- Data Ready: indica que la muestra de 12 bits es valida
    );
end FSM_ADC;

architecture Behavioral of FSM_ADC is

type state_type is (HOLD, FPORCH, SHIFTING, BPORCH); -- Se definen los 4 estados de la FSM
signal state : state_type := HOLD;

signal cnt : integer range 0 to 17 := 0; -- Contador auxiliar para temporizar FPORCH (30 ns) y BPORCH (10 ns) a 200 MHz

begin
    process(clk200, nRST) -- Proceso secuencial que gestiona las transiciones entre estados y tiempos
    begin
        if nRST = '0' then -- Si el reseet esta activado 
            state <= HOLD; -- Se vuelve al estado en reposo (HOLD) y se pone el contador a 0
            cnt <= 0;
            
        elsif clk200'event and clk200 = '1' then
            case state is
                when HOLD => -- Si estamos en el estado de reposo HOLD
                    cnt <= 0; -- Contador a 0
                    if START = '1' then -- Si se recibe un START a 1 se cambia de estado a FPORCH
                        state <= FPORCH;
                    end if;
                
                    when FPORCH =>
                    if cnt = 17 then
                        cnt   <= 0;
                        state <= SHIFTING;
                    else
                        cnt <= cnt + 1;
                    end if;
                        
                when SHIFTING => -- Cuando estamos en el estado de shifting
                    cnt <= 0; -- Se reinicia la cuenta
                    if bit_cnt = 16 then -- Se desplaza constantemente hasta que ShiftRegister confirme los 16 bits leidos
                        state <= BPORCH; -- Cuando llega a 16 se cambia de estado a BPORCH
                    end if;
                
                when BPORCH => -- Cuando estamos en el ultimo estado de BPORCH
                if cnt < 1 then -- Si el contador es 0
                    cnt <= cnt +1; -- Se lleva a 1
                else
                    cnt <= 0; -- Cuando el contador llega a 1 se reinicia
                    state <= HOLD; -- Se cambia al estado de reposo
                end if;
            end case;
        end if;
    end process;
                
    process(state,cnt) -- Proceso combinacional: las salidas dependen unicamente del estado actual
    begin
         case state is 
            when HOLD =>
                CS <= '1'; -- Chip Select desactivado (reposo)
                en_sclk <= '0'; -- Prescaler detenido (SCLK fijo en '1')
                shift_en <= '0'; -- Registro de desplazamiento en reposo
                DRDY <= '0'; -- Dato aun no disponible        
                    
            when FPORCH =>
                if cnt < 12 then
                    CS <= '1'; -- Mantiene CS en alto 60 ns (cumple t_QUIET >= 50 ns del AD7476A)
                else
                    CS <= '0'; -- Baja CS 30 ns antes del primer flanco de SCLK
                end if;
                en_sclk  <= '0'; -- Prescaler detenido (SCLK fijo en '1')
                shift_en <= '0'; -- Registro de desplazamiento en reposo
                DRDY     <= '0'; 
                
             when SHIFTING =>
                CS <= '0'; -- Chip Select activado
                en_sclk <= '1'; -- Acivamos el prescaler
                shift_en <= '1'; -- Se activa el registro de desplazamiento 
                DRDY <= '0';

            when BPORCH =>
                CS <= '0'; -- Chip Select desactivado (reposo)
                en_sclk <= '0'; -- Prescaler detenido (SCLK fijo en '1')
                shift_en <= '0'; -- Registro de desplazamiento en reposo
                DRDY <= '1'; -- Dato disponible
        
        end case;
    end process;

end Behavioral;
