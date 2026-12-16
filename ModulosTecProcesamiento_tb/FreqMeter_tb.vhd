----------------------------------------------------------------------------------
-- Company: Universidad Rey Juan Carlos
-- Engineer: Jorge Flores y Javier Gomez
-- 
-- Create Date: 16.12.2026 12:26:50
-- Design Name: 
-- Module Name: FreqMeter_tb - Behavioral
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

entity FreqMeter_tb is
--  Port ( );
end FreqMeter_tb;

architecture Behavioral of FreqMeter_tb is

    -- Declaracion del componente bajo prueba (UUT)
    component FreqMeter is
        port (
            clk200       : in  STD_LOGIC;
            nRST         : in  STD_LOGIC;
            sample_live  : in  STD_LOGIC_VECTOR(11 downto 0);
            sample_valid : in  STD_LOGIC;
            period_ticks : out STD_LOGIC_VECTOR(31 downto 0);
            freq_valid   : out STD_LOGIC
        );
    end component;

    -- Senales de estimulo e interconexion
    signal clk200       : STD_LOGIC := '0';
    signal nRST         : STD_LOGIC := '0';
    signal sample_live  : STD_LOGIC_VECTOR(11 downto 0) := std_logic_vector(to_unsigned(2048, 12));
    signal sample_valid : STD_LOGIC := '0';

    -- Senales de salida a observar
    signal period_ticks : STD_LOGIC_VECTOR(31 downto 0);
    signal freq_valid   : STD_LOGIC;

    constant TCLK : time := 5 ns; -- Reloj maestro de 200 MHz

begin

    -- Instanciacion de FreqMeter
    UUT : FreqMeter
        port map (
            clk200       => clk200,
            nRST         => nRST,
            sample_live  => sample_live,
            sample_valid => sample_valid,
            period_ticks => period_ticks,
            freq_valid   => freq_valid
        );

    -- Generador de reloj de 200 MHz
    ProcesoCLK : process
    begin
        clk200 <= '0';
        wait for TCLK / 2;
        clk200 <= '1';
        wait for TCLK / 2;
    end process;

    -- Proceso de estimulos con ruido, onda de 25 kHz y onda de 50 kHz
    ProcesoEstimulos : process
    begin
        -- Reset inicial durante 4 ciclos (20 ns)
        nRST         <= '0';
        sample_valid <= '0';
        sample_live  <= std_logic_vector(to_unsigned(2048, 12));
        wait for 4 * TCLK;

        nRST <= '1';
        wait for 4 * TCLK;

        -- PRUEBA 1: Ruido de baja amplitud dentro de la histeresis (2000 <-> 2100)
        -- Ninguna muestra supera TH_HIGH (2148), por lo que freq_valid debe seguir en '0'
        for i in 1 to 6 loop
            if (i mod 2) = 0 then
                sample_live <= std_logic_vector(to_unsigned(2100, 12));
            else
                sample_live <= std_logic_vector(to_unsigned(2000, 12));
            end if;
            sample_valid <= '1';
            wait for TCLK;
            sample_valid <= '0';
            wait for 19 * TCLK; -- 1 muestra cada 100 ns
        end loop;

        -- PRUEBA 2: Senal periodica de 25 kHz (T = 40 us = 8000 ciclos de 200 MHz)
        -- Cada semiciclo dura 20 us = 4000 ciclos (20 muestras * 200 ciclos/muestra)
        for ciclo in 1 to 3 loop
            -- Semiciclo positivo (3000 > TH_HIGH): 20 muestras * 1 us = 20 us
            for m in 1 to 20 loop
                sample_live  <= std_logic_vector(to_unsigned(3000, 12));
                sample_valid <= '1';
                wait for TCLK;
                sample_valid <= '0';
                wait for 199 * TCLK; -- Total por muestra = 200 ciclos (1 us)
            end loop;

            -- Semiciclo negativo (1000 < TH_LOW): 20 muestras * 1 us = 20 us
            for m in 1 to 20 loop
                sample_live  <= std_logic_vector(to_unsigned(1000, 12));
                sample_valid <= '1';
                wait for TCLK;
                sample_valid <= '0';
                wait for 199 * TCLK;
            end loop;
        end loop;
        -- Aqui period_ticks debe marcar exactamente 8000 y freq_valid = '1'

        -- PRUEBA 3: Cambio a senal de 50 kHz (T = 20 us = 4000 ciclos de 200 MHz)
        -- Cada semiciclo dura 10 us = 2000 ciclos (10 muestras * 200 ciclos/muestra)
        for ciclo in 1 to 3 loop
            -- Semiciclo positivo (3000): 10 muestras * 1 us = 10 us
            for m in 1 to 10 loop
                sample_live  <= std_logic_vector(to_unsigned(3000, 12));
                sample_valid <= '1';
                wait for TCLK;
                sample_valid <= '0';
                wait for 199 * TCLK;
            end loop;

            -- Semiciclo negativo (1000): 10 muestras * 1 us = 10 us
            for m in 1 to 10 loop
                sample_live  <= std_logic_vector(to_unsigned(1000, 12));
                sample_valid <= '1';
                wait for TCLK;
                sample_valid <= '0';
                wait for 199 * TCLK;
            end loop;
        end loop;
        -- Aqui period_ticks debe actualizarse exactamente a 4000

        wait for 20 * TCLK;
        wait;
    end process;

end Behavioral;
