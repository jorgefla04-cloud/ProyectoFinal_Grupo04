----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 07.12.2026 11:49:33
-- Design Name: 
-- Module Name: Prescaler_tb - Behavioral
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

entity Prescaler_tb is
-- Un testbench no tiene puertos de entrada/salida
end Prescaler_tb;

architecture Behavioral of Prescaler_tb is

    -- Declaración del componente a verificar (UUT)
    component Prescaler is
        Port (
            nRST   : in  STD_LOGIC;
            CLK100 : in  STD_LOGIC;
            clkDiv : out STD_LOGIC
        );
    end component;

    -- Señales internas para conectar al UUT
    signal nRST   : STD_LOGIC := '0';
    signal CLK100 : STD_LOGIC := '0';
    signal clkDiv : STD_LOGIC;

    -- Periodo del reloj de 100 MHz -> 10 ns
    constant TCLK : time := 5 ns;

begin

    -- Instanciación de la Unidad Bajo Prueba (UUT)
    UUT: Prescaler
        port map (
            nRST   => nRST,
            CLK100 => CLK100,
            clkDiv => clkDiv
        );

    -- Generador de reloj de 100 MHz (5 ns a '0', 5 ns a '1')
    clk_process : process
    begin
        CLK100 <= '0';
        wait for TCLK / 2;
        CLK100 <= '1';
        wait for TCLK / 2;
    end process;

    -- Proceso de estímulos
    stim_proc : process
    begin
        -- 1. Mantener en reset inicial durante 25 ns (clkDiv debe valer '0')
        nRST <= '0';
        wait for 25 ns;

        -- 2. Soltar reset y dejar correr 5 ciclos completos de 25 MHz (5 * 40 ns = 200 ns)
        nRST <= '1';
        wait for 200 ns;

        -- 3. Comprobar reset asíncrono a mitad de funcionamiento
        nRST <= '0';
        wait for 17 ns;

        -- 4. Reactivar y observar 4 ciclos más
        nRST <= '1';
        wait for 160 ns;

        -- Detener la simulación automáticamente
        assert false report "Simulacion del Prescaler completada." severity failure;
        wait;
    end process;

end Behavioral;