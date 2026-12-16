----------------------------------------------------------------------------------
-- Company: Universidad Rey Juan Carlos
-- Engineer: Jorge Flores y Javier Gomez
-- 
-- Create Date: 27.11.2026 11:28:43
-- Design Name: 
-- Module Name: ADCController_tb - Behavioral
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

entity ADCController_tb is
--  Port ( );
end ADCController_tb;

architecture Behavioral of ADCController_tb is

component ADCController is port (
    clk200 : in STD_LOGIC;
    nRST : in STD_LOGIC;
    START : in STD_LOGIC;
    SDATA : in STD_LOGIC;
    CS : out STD_LOGIC;
    SCLK: out STD_LOGIC;
    DRDY : out STD_LOGIC;
    DATA_OUT : out STD_LOGIC_VECTOR (11 downto 0)
    );
end component;

-- Señales internas para estimular entradas
signal clk200 : STD_LOGIC := '0';
signal nRST : STD_LOGIC := '0';
signal START : STD_LOGIC := '0';
signal SDATA : STD_LOGIC := '0';

-- Señales para ver la simulacionde las salidas
signal CS : STD_LOGIC;
signal SCLK : STD_LOGIC;
signal DRDY : STD_LOGIC;
signal DATA_OUT : STD_LOGIC_VECTOR (11 downto 0);

constant TCLK : time := 5 ns; -- Constante del periodo de un ciclo de reloj pARA 200MHz

constant TRAMA1 : STD_LOGIC_VECTOR(15 downto 0) := "000" & "101001011100" & "0"; -- 0xA5C
constant TRAMA2 : STD_LOGIC_VECTOR(15 downto 0) := "000" & "110011010011" & "0"; -- 0xCD3

signal tramaact: STD_LOGIC_VECTOR(15downto 0) := TRAMA1; -- Señal auxiliar del tb para elegir que trama envia el PmodAD1

begin
    UUT : ADCController port map ( -- Instanciacion de señales internas con puertos externos
        clk200 => clk200,
        nRST => nRST,
        START => START,
        SDATA => SDATA,
        CS => CS,
        SCLK => SCLK,
        DRDY => DRDY,
        DATA_OUT => DATA_OUT
        );
        
    ProcesoCLK : process -- Proceso del reloj de 200 MHz
    begin   
        clk200 <= '0';
        wait for TCLK/2; -- Semicicclo de 2.5 ns para nivel baio
        clk200 <= '1';
        wait for TCLK/2; -- Semiciclo de 2.5 ns para nivel alto
    end process;
    
    EmuladorADC : process(CS, SCLK, tramaact) -- Mientras CS = '1' prepara el MSB (bit 15) en SDATA; cuando CS = '0', va sacando el siguiente bit tras cada flanco de subida de SCLK 
    variable bit : integer range 0 to 15 := 15;
    
    begin
        if CS = '1' then -- Si el CS esta activado
            bit := 15; -- El MSB se prepara en SDATA
            SDATA <= '0'; -- SDATA en reposo
        elsif SCLK'event and SCLK = '0' then -- Si hay un flanco de reloj del reloj de 20 MHz
            SDATA <= tramaact(bit) after 2 ns; -- Saca el siguiente bit para el proximo flanco cada 2 ns
            if bit > 0 then -- Si el contador de bits es mayor de 0
                bit := bit - 1; -- Va restando 1 cada flanco de subida
            end if;
        end if;
    end process;

    ProcesoADCController : process
    begin
        nRST         <= '0'; -- Se activa el reset y se deshabilita el disparo de START y se pone la trama1 durante 20 ns
        START        <= '0';
        tramaact <= TRAMA1;
        wait for 4 * TCLK;

        nRST <= '1'; -- Se desactiva el reset durante 20 ns
        wait for 4 * TCLK;

        START <= '1'; -- Se activa el disparo durante 10 ns y se vuelve a deshabilitar
        wait for 2 * TCLK;
        START <= '0';

        wait until DRDY = '1'; -- Esperamos hasta que el controlador active DRDY indicando que TRAMA1 esta lista 
        wait for 1 * TCLK; -- Esperamos 1 ciclo dentro de BPORCH para comprobar DATA_OUT estable

        wait for 10 * TCLK; -- Se espera 100 ns

        tramaact <= TRAMA2; -- Se pone como la actual la segunda trama
        START        <= '1'; -- Se dispara y se vuelve a deshabilitar tras 10 ns
        wait for 2 * TCLK;
        START        <= '0';

        -- Se espera a que termine la segunda conversion
        wait until DRDY = '1';
        wait for 1 * TCLK;

        wait for 10 * TCLK;
        
        wait;
    end process;

end Behavioral;
