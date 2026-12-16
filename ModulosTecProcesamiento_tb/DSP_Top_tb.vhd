----------------------------------------------------------------------------------
-- Company: Universidad Rey Juan Carlos
-- Engineer: Jorge Flores y Javier Gomez
-- 
-- Create Date: 16.12.2026 12:28:34
-- Design Name: 
-- Module Name: DSP_Top_tb - Behavioral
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

entity DSP_Top_tb is
--  Port ( );
end DSP_Top_tb;

architecture Behavioral of DSP_Top_tb is

    -- Declaracion del modulo estructural completo DSP_Top
    component DSP_Top is
        port (
            clk200       : in  STD_LOGIC;
            nRST         : in  STD_LOGIC;
            sample_live  : in  STD_LOGIC_VECTOR(11 downto 0);
            sample_valid : in  STD_LOGIC;
            dc_offset    : in  STD_LOGIC_VECTOR(11 downto 0);
            mav_out      : out STD_LOGIC_VECTOR(11 downto 0);
            mav_ready    : out STD_LOGIC;
            period_ticks : out STD_LOGIC_VECTOR(31 downto 0);
            freq_valid   : out STD_LOGIC
        );
    end component;

    -- Senales internas de estimulo
    signal clk200       : STD_LOGIC := '0';
    signal nRST         : STD_LOGIC := '0';
    signal sample_live  : STD_LOGIC_VECTOR(11 downto 0) := std_logic_vector(to_unsigned(2048, 12));
    signal sample_valid : STD_LOGIC := '0';
    signal dc_offset    : STD_LOGIC_VECTOR(11 downto 0) := std_logic_vector(to_unsigned(2048, 12));

    -- Senales internas de salida a observar en el cronograma
    signal mav_out      : STD_LOGIC_VECTOR(11 downto 0);
    signal mav_ready    : STD_LOGIC;
    signal period_ticks : STD_LOGIC_VECTOR(31 downto 0);
    signal freq_valid   : STD_LOGIC;

    constant TCLK : time := 5 ns; -- Reloj maestro de 200 MHz

begin

    -- Instanciacion de DSP_Top
    UUT : DSP_Top
        port map (
            clk200       => clk200,
            nRST         => nRST,
            sample_live  => sample_live,
            sample_valid => sample_valid,
            dc_offset    => dc_offset,
            mav_out      => mav_out,
            mav_ready    => mav_ready,
            period_ticks => period_ticks,
            freq_valid   => freq_valid
        );

    -- Proceso generador del reloj de 200 MHz
    ProcesoCLK : process
    begin
        clk200 <= '0';
        wait for TCLK / 2;
        clk200 <= '1';
        wait for TCLK / 2;
    end process;

    -- Proceso de estimulos: 512 ciclos * 32 muestras/ciclo = 16.384 muestras Cada muestra llega cada 200 ciclos de reloj (1 us -> fs = 1,00 MSPS)
    -- Periodo = 32 * 200 = 6400 ticks (32 us -> f = 31.250 Hz)
    ProcesoEstimulos : process
    begin
        -- Reset inicial durante 4 ciclos (20 ns)
        nRST         <= '0';
        sample_valid <= '0';
        dc_offset    <= std_logic_vector(to_unsigned(2048, 12));
        sample_live  <= std_logic_vector(to_unsigned(2048, 12));
        wait for 4 * TCLK;

        nRST <= '1';
        wait for 4 * TCLK;

        -- Bucle de 512 periodos exactos (total = 16.384 muestras = 1 ventana MAV)
        for periodo in 1 to 512 loop
            -- Primera mitad del periodo (16 muestras): 2048 + 1200 = 3248 cuentas
            for m in 0 to 15 loop
                sample_live  <= std_logic_vector(to_unsigned(3248, 12));
                sample_valid <= '1';
                wait for TCLK;
                sample_valid <= '0';
                wait for 199 * TCLK;
            end loop;

            -- Segunda mitad del periodo (16 muestras): 2048 - 1200 = 848 cuentas
            for m in 16 to 31 loop
                sample_live  <= std_logic_vector(to_unsigned(848, 12));
                sample_valid <= '1';
                wait for TCLK;
                sample_valid <= '0';
                wait for 199 * TCLK;
            end loop;
        end loop;

        -- Espera final para visualizar con claridad mav_ready = '1' y mav_out = 1200
        wait for 100 * TCLK;
        wait;
    end process;

end Behavioral;
