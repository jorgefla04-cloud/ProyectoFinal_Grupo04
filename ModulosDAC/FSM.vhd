----------------------------------------------------------------------------------
-- Company: Universidad Rey Juan Carlos
-- Engineer: Jorge Flores y Javier Gomez
-- 
-- Create Date: 28.10.2026 15:21:57
-- Design Name: 
-- Module Name: FSM - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: Maquina de estados del DAC Controller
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

entity FSM is Port ( 
    START : in STD_LOGIC; -- Entrada que ordena el inicio de conversion
    nRST : in STD_LOGIC; -- Entrada de reset negado
    clkDiv : in STD_LOGIC; -- Entrada del reloj de 25 MHz
    DONE : out STD_LOGIC; -- Salida que indica si el controlador esta libre ('1') o ocupado ('0')
    LoadData : out STD_LOGIC; -- Salida que ordena al shiftregister para capturar D1
    enShift : out STD_LOGIC; -- Salida que ordena al shiftregister para desplazar los bits hacia 
    nSYNC : out STD_LOGIC -- Salida que delimita la tranma serie en el Pmod DA2
    );
end FSM;

architecture Behavioral of FSM is

type estadosDAC is (SyncData, IDLE, ShiftOut); -- Define los 3 estados de la FSM
signal estactual, estsiguiente : estadosDAC; -- Señales que almacenan el estado presente y el proximo
signal en : std_logic;
signal ShiftCounter : unsigned(3 downto 0); -- Señal contador de 4 bits (0-15) para medir los 16 bits de la trama

begin
    procesoSecuencial : process(clkDiv, nRST ) -- Proceso secuencial. Permite actualizar el estadoactual al siguiente cada ciclo de reloj
    begin
        if nRST = '0' then -- Si esta activo el reset, estado actual en reposo (IDLE)
            estactual <= IDLE;
        elsif clkDiv'event and clkDiv = '1' then -- Si el rest esta desactivado y hay un flanco de subida se actualiza el estado actual al siguiente cada flanco de subida
            estactual <= estsiguiente;
        end if;
    end process;
    
    procesoContador: process(clkDiv, nRST) -- Proceso de contador de shiftcounter
    begin
        if nRST = '0' then -- Si el reset esta activado, pone el contador a 0000
            ShiftCounter <= (others => '0');
        elsif clkDiv'event and clkDiv = '1' then -- Si hay un flanco de subida 
            if en = '1' then-- estactual = IDLE then -- Si el estado actual se encuentra en reposo
--                ShiftCounter <= (others => '0');  -- Pone el contador a 0000
--            elsif estactual = ShiftOut then -- Si el estado actual se encuentra en shiftout shift counter empieza a contar 
                ShiftCounter <= ShiftCounter + 1; 
            end if;
        end if;
    end process;

    procesoCombinacional : process(estactual, START, ShiftCounter) -- Proceso de logica para cambiar de estados
    begin
    
        estsiguiente <= estactual; -- Permanece en el mismo estado si no se cumple alguna condicion de salto
        case estactual is -- Si estamos en el estadoactual
            when IDLE => -- Si estamos en reposo
                if START = '1' then -- Si start vale 1 se cambia de estado hacia shiftout
                    estsiguiente <= ShiftOut;
                end if;
      
            when ShiftOut => -- Si estamos en shiftout
                if ShiftCounter = "1111" then -- cuando shiftcounter llega a 15 (1111) cambia de estado a syncdata
                    estsiguiente <= SyncData;
                end if;
                
            when SyncData => -- Si estamos en syncdata 
                if START = '0' then -- Si start vale 0 se vuelve al estado de reposo
                    estsiguiente <= IDLE;
                end if;
                
        end case;
    end process;
    
    procesoSalidas : process(estactual) -- proceso de salidas 
    begin
        -- Valores iniciales de las salidas
        LoadData <= '0';
        enShift  <= '0';
        DONE     <= '0';
        nSYNC    <= '1';
        en <= '0';
    
        case estactual is -- Valores de las salidas para cada estado
            when IDLE =>
                enShift  <= '0';
                DONE     <= '1';
                nSYNC    <= '1';
                LoadData <= '1';
                   
             when ShiftOut =>
                enShift  <= '1';
                DONE     <= '0';
                nSYNC    <= '0';
                LoadData <= '0';
                en <= '1';
                    
            when SyncData =>
                enShift  <= '0';
                DONE     <= '0';
                nSYNC    <= '1';
                LoadData <= '0';
            end case;
    end process;
    
end Behavioral;
