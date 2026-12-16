----------------------------------------------------------------------------------
-- Company: Universodad Rey Juan Carlos
-- Engineer: Jorge Flores y Javier Gomez
-- 
-- Create Date: 08.12.2026 15:05:11
-- Design Name: 
-- Module Name: MAV_Calc - Behavioral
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

entity MAV_Calc is
    port (
        clk200       : in  STD_LOGIC; -- Entrada de 200 MHz
        nRST         : in  STD_LOGIC; -- Reset negado
        sample_live  : in  STD_LOGIC_VECTOR(11 downto 0); -- Muestra de 12 bits del ADC
        sample_valid : in  STD_LOGIC; -- Pulso DRDY que indica una nueva muestra valida
        dc_offset    : in  STD_LOGIC_VECTOR(11 downto 0); -- Nivel medio (2048 por defecto)
        mav_out      : out STD_LOGIC_VECTOR(11 downto 0); -- MAV en cuentas ADC (0..2048)
        mav_ready    : out STD_LOGIC                      -- Se activa tras completar la 1a ventana
    );
end MAV_Calc;

architecture Behavioral of MAV_Calc is
    signal sample_valid_d : STD_LOGIC := '0';
    signal acc            : unsigned(25 downto 0) := (others => '0'); -- Max: 16384 * 4095 < 2^26
    signal sample_cnt     : unsigned(13 downto 0) := (others => '0'); -- 0 .. 16383
begin
    process(clk200, nRST)
        variable diff      : signed(12 downto 0);
        variable abs_val   : unsigned(12 downto 0);
        variable sum_total : unsigned(25 downto 0);
    begin
        if nRST = '0' then
            sample_valid_d <= '0';
            acc            <= (others => '0');
            sample_cnt     <= (others => '0');
            mav_out        <= (others => '0');
            mav_ready      <= '0';
        elsif rising_edge(clk200) then
            sample_valid_d <= sample_valid;

            -- Deteccion de flanco de subida de sample_valid (1 unica vez por muestra)
            if sample_valid = '1' and sample_valid_d = '0' then
                diff := signed('0' & sample_live) - signed('0' & dc_offset);
                if diff < 0 then
                    abs_val := unsigned(-diff);
                else
                    abs_val := unsigned(diff);
                end if;

                sum_total := acc + resize(abs_val, 26);

                if sample_cnt = 16383 then
                    -- Ultima muestra de la ventana: divide entre 16384 (>> 14) y reinicia
                    mav_out    <= std_logic_vector(sum_total(25 downto 14));
                    mav_ready  <= '1';
                    acc        <= (others => '0');
                    sample_cnt <= (others => '0');
                else
                    acc        <= sum_total;
                    sample_cnt <= sample_cnt + 1;
                end if;
            end if;
        end if;
    end process;
end Behavioral;