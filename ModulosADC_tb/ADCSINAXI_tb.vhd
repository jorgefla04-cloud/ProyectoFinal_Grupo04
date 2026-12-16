----------------------------------------------------------------------------------
-- Company: Universidad Rey Juan CArlos
-- Engineer: Jorge Flores y Javier Gomez
-- 
-- Create Date: 27.11.2026 16:14:41
-- Design Name: 
-- Module Name: ADCSINAXI_tb - Behavioral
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

entity ADCSINAXI_tb is
--  Port ( );
end ADCSINAXI_tb;

architecture Behavioral of ADCSINAXI_tb is

component ADCSINAXI is port (
    clk200 : in STD_LOGIC;
    nRST : in STD_LOGIC;
    axi_start : in STD_LOGIC;
    SDATA : in STD_LOGIC;
    addr_rd : in STD_LOGIC_VECTOR (13 downto 0);
    data_out : out STD_LOGIC_VECTOR (11 downto 0);
    CS : out STD_LOGIC;
    SCLK : out STD_LOGIC;
    sample_live  : out STD_LOGIC_VECTOR (11 downto 0);
    sample_valid : out STD_LOGIC;
    cont_mode    : in  STD_LOGIC;
    capture_done : out STD_LOGIC
    );
end component;

--Señales internas para dar estimulos a las entradas
signal clk200 : STD_LOGIC := '0';
signal nRST : STD_LOGIC := '0';
signal axi_start : STD_LOGIC := '0';
signal SDATA : STD_LOGIC := '0';
signal addr_rd : STD_LOGIC_VECTOR (13 downto 0) := (others => '0');
signal cont_mode : STD_LOGIC := '0';

-- Señales internas para visualizar las salidas
signal data_out : STD_LOGIC_VECTOR (11 downto 0);
signal CS : STD_LOGIC;
signal SCLK : STD_LOGIC;
signal sample_live  : STD_LOGIC_VECTOR (11 downto 0);
signal sample_valid : STD_LOGIC;
signal capture_done : STD_LOGIC;

constant TCLK : time := 5 ns; -- Constante de periodo de un ciclo de reloj de 200 MHz

type array_muestras is array (0 to 2) of STD_LOGIC_VECTOR(11 downto 0); -- Memoria de 3 muestras de prueba
constant MUESTRAS_TEST : array_muestras := (x"A5C", x"CD3", x"123");

begin
    UUT : ADCSINAXI port map (
        clk200 => clk200,
        nRST => nRST,
        axi_start => axi_start,
        SDATA => SDATA,
        addr_rd => addr_rd,
        data_out => data_out,
        CS => CS,
        SCLK => SCLK,
        sample_live  => sample_live,
        sample_valid => sample_valid,
        cont_mode    => cont_mode,
        capture_done => capture_done
        );
        
    ProcesoCLK : process
    begin
        clk200 <= '0';
        wait for TCLK/2; -- Semiciclo de 2.5 ns para nivel bajo
        clk200 <= '1';
        wait for TCLK/2; -- Semiciclo de 2.5 ns para nivel alto
    end process;    
        
    -- Modelo fisico del Pmod AD1 (AD7476A):
    -- Espera bajada de CS, saca "0000" + 12 bits MSB en cada flanco de bajada de SCLK, y avanza muestra al subir CS
    ProcesoPmodAD1 : process
        variable idx_muestra : integer range 0 to 2 := 0;
        variable trama16     : STD_LOGIC_VECTOR(15 downto 0);
    begin
        SDATA <= '0';
        wait until CS'event and CS = '0';

        trama16 := "000" & MUESTRAS_TEST(idx_muestra) & "0";
        
        for i in 15 downto 0 loop
            wait until SCLK'event and SCLK = '0';
            SDATA <= trama16(i) after 2 ns; -- Retardo realista de propagacion del chip
        end loop;

        wait until CS'event and CS = '1';
        SDATA <= '0';
        if idx_muestra < 2 then
            idx_muestra := idx_muestra + 1;
        else
            idx_muestra := 0;
        end if;
    end process;

    ProcesoADCSINAXI : process 
    begin
        -- Reset inicial en modo rafaga (cont_mode = '0')
        nRST      <= '0';
        axi_start <= '0';
        cont_mode <= '0';
        addr_rd   <= (others => '0');
        wait for 5 * TCLK;

        nRST <= '1';
        wait for 4 * TCLK;

        -- Disparo externo de 1 ciclo (simula escritura en registro AXI desde C)
        axi_start <= '1';
        wait for TCLK;
        axi_start <= '0';

        --  Esperamos 2800 ns (3 conversiones completas de 850 ns = 2550 ns; la 4a aun en curso)
        wait for 2800 ns;

        -- Comprobamos que las 3 primeras muestras estan en RAM y la posicion 3 sigue vacia (0x000)
        addr_rd <= std_logic_vector(to_unsigned(0, 14));
        wait for 4 * TCLK;

        addr_rd <= std_logic_vector(to_unsigned(1, 14));
        wait for 4 * TCLK;

        addr_rd <= std_logic_vector(to_unsigned(2, 14));
        wait for 4 * TCLK;

        addr_rd <= std_logic_vector(to_unsigned(3, 14));
        wait for 4 * TCLK;

        -- Dejamos completar toda la rafaga de 16384 muestras (~13.93 ms)
        wait until capture_done = '1';
        wait for 20 * TCLK;

        -- Leemos la ultima posicion de memoria (16383 = 0x3FFF; 16383 mod 3 = 0 -> 0xA5C)
        addr_rd <= std_logic_vector(to_unsigned(16383, 14));
        wait for 4 * TCLK;

        wait for 50 ns;
        wait;
    end process;

end Behavioral;
