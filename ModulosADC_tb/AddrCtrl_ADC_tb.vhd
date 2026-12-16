----------------------------------------------------------------------------------
-- Company: Universidad Rey Juan Carlos
-- Engineer: Jorge Flores y Javier Gomez
-- 
-- Create Date: 27.11.2026 15:45:15
-- Design Name: 
-- Module Name: AddrCtrl_ADC_tb - Behavioral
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

entity AddrCtrl_ADC_tb is
--  Port ( );
end AddrCtrl_ADC_tb;

architecture Behavioral of AddrCtrl_ADC_tb is

component AddrCtrl_ADC is port ( -- Declaracion de entradas y salidas de AddrCtrl_ADC
    clk200 : in STD_LOGIC;
    nRST : in STD_LOGIC;
    DRDY : in STD_LOGIC;
    axi_start : in STD_LOGIC;
    addr_wr : out STD_LOGIC_VECTOR(13 downto 0);
    START : out STD_LOGIC;
    cont_mode : in STD_LOGIC;
    capture_done : out STD_LOGIC
    );
end component;

-- Señales internas que estimulan las entradas
signal clk200 : STD_LOGIC := '0';
signal nRST : STD_LOGIC := '0';
signal DRDY : STD_LOGIC := '0';
signal axi_start : STD_LOGIC := '0';
signal cont_mode : STD_LOGIC := '0';

-- Señales internas de salidas para observar en la simulacion
signal addr_wr : STD_LOGIC_VECTOR (13 downto 0);
signal START : STD_LOGIC;
signal capture_done : STD_LOGIC;

constant TCLK : time := 5 ns; -- Constante de periodo de un ciclo de reloj de 200 MHz

begin
    UUT : AddrCtrl_ADC port map (
        clk200 => clk200,
        nRST => nRST,
        DRDY => DRDY,
        axi_start => axi_start,
        addr_wr => addr_wr,
        START => START,
        capture_done => capture_done,
        cont_mode    => cont_mode
        );
        
    ProcesoCLK : process
    begin
        clk200 <= '0';
        wait for TCLK/2; -- Semiciclo de 2.5 ns para nivel bajo
        clk200 <= '1';
        wait for TCLK/2; -- Semiciclo de 2.5 ns para nivel alto
    end process;
    
    ProcesoAddrCtrl_ADC : process
    begin
        nRST <= '0'; -- Se activa el reset y se inicializan a 0 DRDY y axi_start durante 20 ns
        DRDY <= '0';
        axi_start <= '0';
        cont_mode <= '0';
        wait for 4 * TCLK;

        nRST <= '1'; --Se desactiva el reset y se espera 3 ciclos de reloj
        wait for 3 * TCLK;

        axi_start <= '1'; -- Se hace un disparo externo mediante el axi_start espera un ciclo y vuelve a 0
        wait for TCLK;
        axi_start <= '0';

        for i in 1 to 3 loop -- Simulamos 3 conversiones seguidas cada vez que llega DRDY (10 ns), addr_wr debe incrementar en 1 y START debe volver a activarse para la siguiente muestra
            wait for 8 * TCLK;  -- Espera simulada de conversion
            DRDY <= '1';        -- Fin de conversion (BPORCH dura 10 ns)
            wait for 2 * TCLK;
            DRDY <= '0';
        end loop;
        
        for i in 4 to 16384 loop
            wait for 2 * TCLK;
            DRDY <= '1';
            wait for 2 * TCLK;

            DRDY <= '0';
        end loop;

        wait for 6 * TCLK;

        cont_mode <= '1';
        axi_start <= '1';
        wait for TCLK;
        axi_start <= '0';

        for i in 1 to 16384 loop
            wait for 2 * TCLK;
            DRDY <= '1';
            wait for 2 * TCLK;

            DRDY <= '0';
        end loop;

        wait for 6 * TCLK; 
        wait;
    end process;

end Behavioral;
