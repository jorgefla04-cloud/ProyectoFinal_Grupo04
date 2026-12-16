----------------------------------------------------------------------------------
-- Company: Universidad Rey Juan Carlos
-- Engineer: Jorge Flores y Javier Gomez
-- 
-- Create Date: 10.11.2026 17:31:46
-- Design Name: 
-- Module Name: DACSINAXI20 - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: DACSINAXI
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

entity DACSINAXI20 is Port ( 
        clk100   : in  STD_LOGIC; -- Entrada de reloj de 100 MHz
        nRST     : in  STD_LOGIC; -- Reset negado
        wr_en    : in  STD_LOGIC; -- Enable de escritura
        axi_start : in  STD_LOGIC;  -- Señal externa de disparo inicial
        addr_wr  : in  STD_LOGIC_VECTOR (13 downto 0); -- Celda de la RAM
        data_in  : in  STD_LOGIC_VECTOR (11 downto 0); -- Dato 
        D1       : out STD_LOGIC; -- Salida Pmod DAC
        nSYNC    : out STD_LOGIC; 
        CLK_OUT  : out STD_LOGIC
    );
end DACSINAXI20;

architecture Structural of DACSINAXI20 is
component RAM is -- Declaracion de entradas y salidas de la RAM
    Port ( 
        CLK100   : in  STD_LOGIC;
        wr_en    : in  STD_LOGIC;
        addr_wr  : in  STD_LOGIC_VECTOR (13 downto 0);
        data_in  : in  STD_LOGIC_VECTOR (11 downto 0);
        addr_rd  : in  STD_LOGIC_VECTOR (13 downto 0);
        data_out : out STD_LOGIC_VECTOR (11 downto 0));
end component;

component AddrCtrl is -- Declaracion de entradas y salidas de la Addrctr
    Port ( 
        clk100  : in  STD_LOGIC;
        nRST    : in  STD_LOGIC;
        axi_start : in  STD_LOGIC;
        DONE    : in  STD_LOGIC;
        addr_rd : out STD_LOGIC_VECTOR (13 downto 0);
        START   : out STD_LOGIC
    );
end component;

component DACController is -- Declaracion de entradas y salidas del DACController
    Port ( 
        CLK100  : in STD_LOGIC;
        nRST    : in STD_LOGIC;
        START   : in STD_LOGIC;
        DATA1   : in STD_LOGIC_VECTOR (11 downto 0);
        DONE    : out STD_LOGIC;
        D1      : out STD_LOGIC;
        nSYNC   : out STD_LOGIC;
        CLK_OUT : out STD_LOGIC
    );
    end component;

-- Cables internos para conectar entradas y salidas entre modulos
signal cable_DONE    : STD_LOGIC;
signal cable_START   : STD_LOGIC;
signal cable_addr_rd : STD_LOGIC_VECTOR (13 downto 0);
signal cable_data    : STD_LOGIC_VECTOR (11 downto 0);

begin
    Inst_RAM: RAM -- Instanciacion de puertos externos y señales internas
        port map (
            CLK100   => clk100,
            wr_en    => wr_en,           
            addr_wr  => addr_wr,       
            data_in  => data_in,       
            addr_rd  => cable_addr_rd, -- De cable interno (desde el AXI) a salida 
            data_out => cable_data -- De salida a cable interno (hacia el DACController)
        );

    Inst_AddrCtrl: AddrCtrl
        port map (
            axi_start => axi_start, 
            clk100  => clk100,
            nRST    => nRST,
            DONE    => cable_DONE, -- De salida (desde el DACController) hasta entrada de AddrCtrl
            addr_rd => cable_addr_rd, -- De salida (desde Addrctrl) hasta entrada de la RAM
            START   => cable_START -- De salida de AddrCtrl hasta la puerta OR y posteriori a la entrada del DAController
        );

    Inst_DACController: DACController
        port map (
            CLK100  => clk100,
            nRST    => nRST,
            START   => cable_START, -- De puerta OR hasta la entrada 
            DATA1   => cable_data, -- Cable interno de data out a la entrada de DATA1
            DONE    => cable_DONE,  -- De salida con cable interno hacia el AddrCtrl
            D1      => D1,             
            nSYNC   => nSYNC,       
            CLK_OUT => CLK_OUT        
        );

end Structural;
