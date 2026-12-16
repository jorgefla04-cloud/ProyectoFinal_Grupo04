----------------------------------------------------------------------------------
-- Company: Universidad Rey Juan Carlos 
-- Engineer: Jorge Flores y Javier Gomez
-- 
-- Create Date: 08.12.2026 15:02:16
-- Design Name: 
-- Module Name: FreqMeter - Behavioral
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

entity FreqMeter is
    port (
        clk200       : in  STD_LOGIC; -- Entrada reloj de 200 MHz
        nRST         : in  STD_LOGIC; --  Reset negado
        sample_live  : in  STD_LOGIC_VECTOR(11 downto 0); -- Muestra de 12 bits dl ADC
        sample_valid : in  STD_LOGIC; -- Pulso DRDy que indica que es una muestra valida
        period_ticks : out STD_LOGIC_VECTOR(31 downto 0); -- Periodo medido en ciclos de reloj de 200 Mhz
        freq_valid   : out STD_LOGIC -- '1' si hay senal periodica activa
    );
end FreqMeter;

architecture Behavioral of FreqMeter is
    -- Umbrales Schmitt Trigger alrededor del punto medio 2048 (+/- 100 cuentas ~ +/- 80 mV)
    constant TH_HIGH        : unsigned(11 downto 0) := to_unsigned(2148, 12); -- Umbral superior de disparo ascendente
    constant TH_LOW         : unsigned(11 downto 0) := to_unsigned(1948, 12); -- Umbral inferior de rearme descendente
    constant TIMEOUT_CYCLES : unsigned(31 downto 0) := to_unsigned(100000000, 32); -- Limite de inactividad: 100.000.000 ciclos * 5 ns = 0,5 s (frecuencia minima medible: 2 Hz)

    -- Señales internas 
    signal sample_valid_d  : STD_LOGIC := '0';
    signal above_mid       : STD_LOGIC := '0';
    signal first_edge_seen : STD_LOGIC := '0';
    signal clk_cnt         : unsigned(31 downto 0) := (others => '0');
    
begin
    process(clk200, nRST)
        variable zero_cross_up : STD_LOGIC;
    begin
        if nRST = '0' then -- Si se activa el reset todo a 0
            sample_valid_d  <= '0';
            above_mid       <= '0';
            first_edge_seen <= '0';
            clk_cnt         <= (others => '0');
            period_ticks    <= (others => '0');
            freq_valid      <= '0';
        elsif clk200'event and clk200 = '1' then
            sample_valid_d <= sample_valid;
            zero_cross_up  := '0';

            -- Evaluacion de cruce por cero con histeresis en cada nueva muestra
            if sample_valid = '1' and sample_valid_d = '0' then
                if above_mid = '0' and unsigned(sample_live) > TH_HIGH then
                    above_mid     <= '1';
                    zero_cross_up := '1';
                elsif above_mid = '1' and unsigned(sample_live) < TH_LOW then
                    above_mid <= '0';
                end if;
            end if;

            -- Medida de periodo en ciclos de 200 MHz
            if zero_cross_up = '1' then
                if first_edge_seen = '1' and clk_cnt > 100 then
                    period_ticks <= std_logic_vector(clk_cnt);
                    freq_valid   <= '1';
                end if;
                first_edge_seen <= '1';
                clk_cnt         <= (others => '0');
            elsif clk_cnt >= TIMEOUT_CYCLES then
                -- Sin cruces en 0.5 s (senal continua o desconectada): frecuencia = 0 Hz
                period_ticks    <= (others => '0');
                freq_valid      <= '0';
                first_edge_seen <= '0';
                clk_cnt         <= (others => '0');
            else
                clk_cnt <= clk_cnt + 1;
            end if;
        end if;
    end process;
end Behavioral;
