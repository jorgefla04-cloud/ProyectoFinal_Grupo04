----------------------------------------------------------------------------------
-- Company: Universidad Rey Juan Carlos
-- Engineer: Jorge Flores y Javier Gomez
-- 
-- Create Date: 27.11.2026 13:34:05
-- Design Name: 
-- Module Name: Counter_ADC - Behavioral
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


-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity Counter_ADC is
    Port ( 
        clk200 : in  STD_LOGIC; -- Entrada de ciclo de reloj
        nRST : in  STD_LOGIC; -- Entrada de reset negado
        enCnt : in  STD_LOGIC; -- Pulso generado por el detflanco
        addr_wr : out STD_LOGIC_VECTOR (13 downto 0); -- Salida de la direccion de escritua de 14 bits conectada a la RAM
        clear : in  STD_LOGIC; -- Reinicia cuenta y flag full al lanzar nueva captura
        full : out STD_LOGIC  -- '1' cuando se han guardado las 16384 muestras (0..16383)
    );
end Counter_ADC;

architecture Behavioral of Counter_ADC is
    signal full_int : STD_LOGIC := '0'; -- Señal para saber si se ha guardado las 16k muestras
    signal addr : unsigned(13 downto 0) := (others => '0'); -- Señal interna de la direccion para poder usarla en el proceos
begin
    process (clk200, nRST)
    begin
        if nRST = '0' then -- Si nRST esta activo reinicia ambas señales
            addr <= (others => '0'); -- a 0000...
            full_int <= '0';
        elsif clk200'event and clk200 = '1' then -- Si hay un flanco de reloj
            if clear = '1' then -- Si se activa clear se reinicia a 0 tambien
                addr <= (others => '0');
                full_int <= '0';
            elsif enCnt = '1' and full_int = '0' then -- Si esta habilitado el enable
                if addr = 16383 then --  Si llega a la direccion maxima 
                    full_int <= '1'; -- Guarda las 16 k muestras
                else
                    addr <= addr + 1; --  Si no ha llegado a la direccion maxima va sumando de uno en uno 
                end if;
            end if;
        end if;
    end process;

    addr_wr <= std_logic_vector(addr); -- Asignacion de la señal interna y la salida real
    full    <= '1' when (full_int = '1' or (addr = 16383 and enCnt = '1')) else '0'; -- Se activa combinacionalmente en el mismo ciclo en que llega la muestra 16383 para evitar que AddrCtrl_ADC dispare una conversion 16384 extra
end Behavioral;
