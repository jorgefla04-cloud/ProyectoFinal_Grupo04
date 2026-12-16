----------------------------------------------------------------------------------
-- Company: Universidad Rey Juan Carlos
-- Engineer: Jorge Flores y Javier Gomez
-- 
-- Create Date: 10.11.2026 17:38:13
-- Design Name: 
-- Module Name: DACSINAXI20_tb - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: tb del Conjunto DACSINAXI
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

entity DACSINAXI20_tb is
end DACSINAXI20_tb;

architecture Behavioral of DACSINAXI20_tb is

component DACSINAXI20 is -- Declaracion de entradas y salidas de DACSINAXI
    Port ( 
        clk100   : in  STD_LOGIC;
        nRST     : in  STD_LOGIC;
        wr_en    : in  STD_LOGIC;
        addr_wr  : in  STD_LOGIC_VECTOR (13 downto 0);
        data_in  : in  STD_LOGIC_VECTOR (11 downto 0);
        D1       : out STD_LOGIC;
        nSYNC    : out STD_LOGIC;
        axi_start : in STD_LOGIC;
        CLK_OUT  : out STD_LOGIC
    );
end component;

-- Señales internas del tb que estimularan las entradas del modulo. Entradas inicializadas a 0 para no tener estados 'U' al empezar
signal clk100  : STD_LOGIC := '0';
signal nRST     : STD_LOGIC := '0';
signal axi_start : STD_LOGIC := '0';
signal wr_en    : STD_LOGIC := '0';
signal addr_wr  : STD_LOGIC_VECTOR (13 downto 0) := (others => '0');
signal data_in  : STD_LOGIC_VECTOR (11 downto 0) := (others => '0');

-- Señales de salida físicas del sistema
signal D1     : STD_LOGIC;
signal nSYNC    : STD_LOGIC;
signal CLK_OUT  : STD_LOGIC;

constant TCLK100 : time := 5 ns; -- Constante del periodo del ciclo de reloj para 100 MHZ

begin
    UUT: DACSINAXI20 PORT MAP ( -- Instanciacion de señales internas y puertos externos
        axi_start => axi_start,
        clk100   => clk100,
        nRST     => nRST,
        wr_en    => wr_en,
        addr_wr  => addr_wr,
        data_in  => data_in,
        D1       => D1,
        nSYNC    => nSYNC,
        CLK_OUT  => CLK_OUT
    );

    ProcesoCLK : process
    begin
        clk100 <= '0';
        wait for TCLK100 / 2; -- Semiciclo de 5 ns para nivel bajo
        clk100 <= '1';
        wait for TCLK100 / 2; -- Semiciclo de 5 ns para nivel alto
    end process;

    ProcesoDAC: process
    begin
        nRST <= '0'; -- Se inicia con el reset activado y el enable de escribir y el disparo desactivados
        wr_en <= '0';
        axi_start <= '0';
        wait for 50 ns; -- Se espera 50 ns
        
        nRST <= '1'; -- Se desactiva el reset y se espera 50 ns
        wait for 50 ns;
        
        addr_wr <= std_logic_vector(to_unsigned(0, 14)); -- Direccion 0 para cargar en la RAM 
        data_in <= x"A5A"; -- Dato 
        wr_en   <= '1'; -- Se activa escritura
        wait for TCLK100; -- Se espera 10 ns
        
        addr_wr <= std_logic_vector(to_unsigned(1, 14)); -- Se carga otro dato en la direccion 1
        data_in <= x"FFF";
        wait for TCLK100;

        addr_wr <= std_logic_vector(to_unsigned(2, 14));
        data_in <= x"000";
        wait for TCLK100;

        addr_wr <= std_logic_vector(to_unsigned(3, 14));
        data_in <= x"888";
        wait for TCLK100;
        
        wr_en <= '0'; -- Se deshabilita el enable de escribir
        wait for 40 ns; 
        
        axi_start <= '1'; -- Se da el disparo inicial
        wait for TCLK100;
        axi_start <= '0'; -- Tras un ciclo de reloj se vuelve a 0 

        -- A partir de aquí, el AddrCtrl y el DACController se coordinan solos.
        -- Cada trama de 16 bits tarda unos 640 ns en enviarse.
        -- Dejamos simulando el sistema durante 3.5 microsegundos (3500 ns)
        -- para poder ver en el cronograma cómo se envían varios de los
        -- datos que acabamos de cargar en memoria de forma secuencial.
        wait for 3500 ns;
        
        wait;
    end process;

end Behavioral;
