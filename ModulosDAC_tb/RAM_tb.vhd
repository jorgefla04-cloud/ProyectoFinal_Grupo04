----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 10.11.2026 16:02:19
-- Design Name: 
-- Module Name: RAM_TB - Behavioral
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

entity RAM_tb is
-- El Testbench no posee puertos externos
end RAM_tb;

architecture Behavioral of RAM_tb is

    -- 1. Declaración de la Entidad bajo prueba (DUT)
    component RAM is
        Port ( 
            clk100   : in  STD_LOGIC;
            wr_en    : in  STD_LOGIC;
            addr_wr  : in  STD_LOGIC_VECTOR (13 downto 0);
            data_in  : in  STD_LOGIC_VECTOR (11 downto 0);
            addr_rd  : in  STD_LOGIC_VECTOR (13 downto 0);
            data_out : out STD_LOGIC_VECTOR (11 downto 0)
        );
    end component;

    -- 2. Señales de estímulo e interconexión
    signal clk100   : STD_LOGIC := '0';
    signal wr_en    : STD_LOGIC := '0';
    signal addr_wr  : STD_LOGIC_VECTOR (13 downto 0) := (others => '0');
    signal data_in  : STD_LOGIC_VECTOR (11 downto 0) := (others => '0');
    signal addr_rd  : STD_LOGIC_VECTOR (13 downto 0) := (others => '0');
    signal data_out : STD_LOGIC_VECTOR (11 downto 0);

    -- Periodo de reloj principal (100 MHz -> 10 ns)
    constant clk_period : time := 5 ns;

begin

    -- 3. Instanciación del módulo RAM
    UUT: RAM
        port map (
            clk100   => clk100,
            wr_en    => wr_en,
            addr_wr  => addr_wr,
            data_in  => data_in,
            addr_rd  => addr_rd,
            data_out => data_out
        );

    -- 4. Generación síncrona del reloj de 100 MHz
    clk_process : process
    begin
        clk100 <= '0';
        wait for clk_period / 2;
        clk100 <= '1';
        wait for clk_period / 2;
    end process;

    -- 5. Proceso de estímulos de Escritura y Lectura
    stim_proc: process
    begin
        -- Reposo inicial
        wr_en   <= '0';
        addr_wr <= (others => '0');
        data_in <= (others => '0');
        addr_rd <= (others => '0');
        wait for 40 ns;

        
        -- ESCRITURA EN MEMORIA (wr_en = '1')
       
        wr_en <= '1';

        -- Escritura en Dir 0: Dato 0xA5A
        addr_wr <= std_logic_vector(to_unsigned(0, 14));
        data_in <= x"A5A";
        wait for clk_period;

        -- Escritura en Dir 1: Dato 0xFFF
        addr_wr <= std_logic_vector(to_unsigned(1, 14));
        data_in <= x"FFF";
        wait for clk_period;

        -- Escritura en Dir 2: Dato 0x123
        addr_wr <= std_logic_vector(to_unsigned(2, 14));
        data_in <= x"123";
        wait for clk_period;

        -- Escritura en Dir 16383 (última posición): Dato 0x800
        addr_wr <= std_logic_vector(to_unsigned(16383, 14));
        data_in <= x"800";
        wait for clk_period;

        -- Desactivación del canal de escritura
        wr_en   <= '0';
        data_in <= (others => '0');
        wait for 20 ns;

       
        -- LECTURA EN MEMORIA (wr_en = '0')
        
        -- Leer Dir 0 -> Esperado en data_out
        addr_rd <= std_logic_vector(to_unsigned(0, 14));
        wait for clk_period;

        -- Leer Dir 1 -> Esperado en data_out
        addr_rd <= std_logic_vector(to_unsigned(1, 14));
        wait for clk_period;

        -- Leer Dir 2 -> Esperado en data_out: 0x123
        addr_rd <= std_logic_vector(to_unsigned(2, 14));
        wait for clk_period;

        -- Leer Dir 16383 -> Esperado en data_out: 0x800
        addr_rd <= std_logic_vector(to_unsigned(16383, 14));
        wait for clk_period;

        wait for 50 ns;
        wait;
    end process;

end Behavioral;
