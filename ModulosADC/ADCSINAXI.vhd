----------------------------------------------------------------------------------
-- Company: Universidad Rey Juan CArlos
-- Engineer: Jorge Flores y HJavier Gomez
-- 
-- Create Date: 27.11.2026 16:00:00
-- Design Name: 
-- Module Name: ADCSINAXI - Behavioral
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

entity ADCSINAXI is port (
    clk200 : in STD_LOGIC; -- Reloj de 200 MHz
    nRST : in STD_LOGIC; -- Reset negado
    axi_start : in STD_LOGIC; -- Disparo para muestra inicial
    SDATA : in STD_LOGIC; -- Entrada de datos serie desde el Pmod AD1
    addr_rd : in STD_LOGIC_VECTOR (13 downto 0); -- Direccion de lectura 
    data_out : out STD_LOGIC_VECTOR (11 downto 0); -- Muestra de 12 bits leida de la RAM
    CS : out STD_LOGIC; --Chip select
    SCLK : out STD_LOGIC; -- Reloj de 20 MHz
    sample_live : out STD_LOGIC_VECTOR (11 downto 0); -- Muestra directa del ADC hacia MAV / Freq
    sample_valid : out STD_LOGIC; -- Pulso DRDY (hacia MAV / Freq)
    cont_mode : in  STD_LOGIC := '0'; -- Opcional: si no se conecta, captura 16384 y para
    capture_done : out STD_LOGIC                     -- '1' cuando la RAM tiene 16384 muestras
    );
end ADCSINAXI;

architecture Behavioral of ADCSINAXI is

component RAM_ADC is port ( -- Decalaracion de entradas y salidas de submodulo RAM_ADC
    clk200 : in STD_LOGIC;
    we : in STD_LOGIC;
    addr_wr : in STD_LOGIC_VECTOR(13 downto 0);
    din : in STD_LOGIC_VECTOR (11 downto 0);
    addr_rd : in STD_LOGIC_VECTOR (13 downto 0);
    dout : out STD_LOGIC_VECTOR (11 downto 0)
    );
end component;

component AddrCtrl_ADC is port (
    clk200 : in STD_LOGIC;
    nRST : in STD_LOGIC;
    DRDY : in STD_LOGIC;
    axi_start : in STD_LOGIC;
    addr_wr : out STD_LOGIC_VECTOR (13 downto 0);
    START : out STD_LOGIC;
    cont_mode : in STD_LOGIC;
    capture_done : out STD_LOGIC
    );
end component;

component ADCController is port (
    clk200 : in STD_LOGIC;
    nRST : in STD_LOGIC;
    DRDY : out STD_LOGIC;
    SDATA : in STD_LOGIC;
    CS : out STD_LOGIC;
    SCLK : out STD_LOGIC;
    DATA_OUT : out STD_LOGIC_VECTOR (11 downto 0);
    START : in STD_LOGIC
    );
end component;

-- Cables internos para interconectar los 3 bloques
signal cable_DRDY : STD_LOGIC;
signal cable_START : STD_LOGIC;
signal cable_addr_wr : STD_LOGIC_VECTOR (13 downto 0);
signal cable_data : STD_LOGIC_VECTOR (11 downto 0);

begin

    sample_live  <= cable_data;
    sample_valid <= cable_DRDY;
    
    InstRAM_ADC : RAM_ADC -- Instanciacion de señales internas y puertos externos
    port map (
        clk200  => clk200,
        we => cable_DRDY, -- DRDY habilita la escritura en RAM al terminar cada muestra
        addr_wr => cable_addr_wr, -- Direccion generada por AddrCtrl_ADC
        din => cable_data, -- Muestra de 12 bits capturada por ADCController
        addr_rd => addr_rd, -- Direccion de lectura externa 
        dout => data_out -- Dato leido hacia AXI / procesado
        );

    InstAddrCtrl_ADC : AddrCtrl_ADC
    port map (
        clk200 => clk200,
        nRST => nRST,
        DRDY=> cable_DRDY, -- Recibe DRDY de ADCController para avanzar direccion
        axi_start => axi_start, -- Recibe el pulso de arranque externo
        addr_wr => cable_addr_wr, -- Entrega la direccion de escritura a RAM_ADC
        START => cable_START, -- Entrega el pulso START registrado a ADCController
        cont_mode    => cont_mode,
        capture_done => capture_done
    );

    InstADCController : ADCController
    port map (
        clk200 => clk200,
        nRST => nRST,
        START => cable_START, -- Recibe START desde AddrCtrl_ADC
        SDATA => SDATA, -- Pin fisico serie del Pmod AD1
        CS => CS, -- Pin fisico Chip Select del Pmod AD1
        SCLK => SCLK, -- Pin fisico SCLK (20 MHz) del Pmod AD1
        DRDY => cable_DRDY, -- Avisa a AddrCtrl_ADC y escribe en RAM_ADC
        DATA_OUT => cable_data -- Entrega los 12 bits paralelos a RAM_ADC
    );

end Behavioral;
