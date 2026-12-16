----------------------------------------------------------------------------------
-- Company: Universoidad Rey Juan Carlos
-- Engineer: Jorge Flores y Javier Gomez
-- 
-- Create Date: 16.12.2026 12:24:13
-- Design Name: 
-- Module Name: MAV_Calc_tb - Behavioral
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

entity MAV_Calc_tb is
--  Port ( );
end MAV_Calc_tb;

architecture Behavioral of MAV_Calc_tb is

    -- Declaracion del componente bajo prueba (UUT)
    component MAV_Calc is
        port (
            clk200       : in  STD_LOGIC;
            nRST         : in  STD_LOGIC;
            sample_live  : in  STD_LOGIC_VECTOR(11 downto 0);
            sample_valid : in  STD_LOGIC;
            dc_offset    : in  STD_LOGIC_VECTOR(11 downto 0);
            mav_out      : out STD_LOGIC_VECTOR(11 downto 0);
            mav_ready    : out STD_LOGIC
        );
    end component;

    --  Senales de estimulo 
    signal clk200       : STD_LOGIC := '0';
    signal nRST         : STD_LOGIC := '0';
    signal sample_live  : STD_LOGIC_VECTOR(11 downto 0) := std_logic_vector(to_unsigned(2048, 12));
    signal sample_valid : STD_LOGIC := '0';
    signal dc_offset    : STD_LOGIC_VECTOR(11 downto 0) := std_logic_vector(to_unsigned(2048, 12));

    --  Senales de salida a observar 
    signal mav_out      : STD_LOGIC_VECTOR(11 downto 0);
    signal mav_ready    : STD_LOGIC;

    -- Periodo del reloj de 200 MHz (5 ns)
    constant TCLK : time := 5 ns;

begin
     -- Instanciacion de MAV_Calc conectando puertos con senales internas
    UUT : MAV_Calc
        port map (
            clk200       => clk200,
            nRST         => nRST,
            sample_live  => sample_live,
            sample_valid => sample_valid,
            dc_offset    => dc_offset,
            mav_out      => mav_out,
            mav_ready    => mav_ready
        );

    -- Proceso generador del reloj de 200 MHz
    ProcesoCLK : process
    begin
        clk200 <= '0';
        wait for TCLK / 2;
        clk200 <= '1';
        wait for TCLK / 2;
    end process;

    --  Proceso de estimulos: envia dos ventanas de 16.384 muestras cada una
    ProcesoEstimulos : process
    begin
        -- Estado inicial en reset durante 4 ciclos (20 ns)
        nRST         <= '0';
        sample_valid <= '0';
        dc_offset    <= std_logic_vector(to_unsigned(2048, 12)); -- Nivel medio 1,65 V
        sample_live  <= std_logic_vector(to_unsigned(2048, 12));
        wait for 4 * TCLK;

        -- Liberamos el reset (mav_ready = '0', mav_out = 0)
        nRST <= '1';
        wait for 4 * TCLK;

        -- VENTANA 1: 16.384 muestras alternando +1000 (3048) y -1000 (1048)
        -- Valor teorico esperado al finalizar: mav_out = 1000, mav_ready = '1'
        for i in 0 to 16383 loop
            if (i mod 2) = 0 then
                sample_live <= std_logic_vector(to_unsigned(3048, 12)); -- 2048 + 1000
            else
                sample_live <= std_logic_vector(to_unsigned(1048, 12)); -- 2048 - 1000
            end if;
            sample_valid <= '1';   -- Pulso de muestra valida (1 ciclo = 5 ns)
            wait for TCLK;
            sample_valid <= '0';   -- Baja sample_valid para preparar el siguiente flanco
            wait for TCLK;
        end loop;

        -- Pausa de observacion entre ventanas (20 ns)
        wait for 4 * TCLK;

        -- VENTANA 2: 16.384 muestras con desviacion constante de +500 (2548)
        -- Valor teorico esperado al finalizar: mav_out = 500
        for i in 0 to 16383 loop
            sample_live  <= std_logic_vector(to_unsigned(2548, 12)); -- 2048 + 500
            sample_valid <= '1';
            wait for TCLK;
            sample_valid <= '0';
            wait for TCLK;
        end loop;

        wait for 10 * TCLK;
        wait; -- Detiene el proceso de estimulos al terminar
    end process;

end Behavioral;
