----------------------------------------------------------------------------------
-- Company: Universidad Rey Juan CArlos
-- Engineer: Jorge Fores y Javier Gomez
-- 
-- Create Date: 10.11.2026 16:19:40
-- Design Name: 
-- Module Name: AddrCtrl - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: Addr Ctrl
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

entity AddrCtrl is Port ( 
    clk100  : in  STD_LOGIC; -- Entrada de ciclo de reloj
    nRST    : in  STD_LOGIC; -- Entrada de reset negado
    DONE    : in  STD_LOGIC; -- Entrada para saber si ha terminado la converison
    axi_start : in  STD_LOGIC; -- Entrada de orden externa de iniicio para lanzar la primera muestra
    addr_rd : out STD_LOGIC_VECTOR (13 downto 0); -- Salida de la lectura de 14 bits 
    START   : out STD_LOGIC -- Pulso registrado de arranque 
    );
end AddrCtrl;

architecture Structural of AddrCtrl is

component DetFlanco is -- Declaracion de entradas y salidas de DetFlanco
    Port ( 
        clk100 : in  STD_LOGIC;
        nRST   : in  STD_LOGIC;
        DONE   : in  STD_LOGIC;
        enCnt  : out STD_LOGIC
    );
end component;

component Counter is -- Declaracion de entradas y salidas de Counter
    Port ( 
        clk100  : in  STD_LOGIC;
        nRST    : in  STD_LOGIC;
        enCnt   : in  STD_LOGIC;
        addr_rd : out STD_LOGIC_VECTOR (13 downto 0)
    );
end component;

component Register_Ctrl is -- Declaracion de entradas y salidas de Register_ctrl
    Port ( 
        clk100 : in  STD_LOGIC;
        nRST   : in  STD_LOGIC;
        enCnt  : in  STD_LOGIC;
        START  : out STD_LOGIC
    );
end component;

-- 2. Señal interna entre entradas y salidas entre modulos
signal cable_enCnt : STD_LOGIC; -- Cable para enCnt
signal cable_start : STD_LOGIC; -- Cable para lanzar primera 

begin
    cable_start <= cable_enCnt or axi_start; -- Puerta OR que permite disparar el registro de arranque tanto por una orden inicial externa axi_start como por el fin de la muestra anterior emCnt
    Inst_DetFlanco: DetFlanco -- Instanciaciones de señales internas y puertos externos
        port map (
            clk100 => clk100,
            nRST   => nRST,
            DONE   => DONE,
            enCnt  => cable_enCnt -- Salida a cable interno
        );

    Inst_Counter: Counter
        port map (
            clk100  => clk100,
            nRST    => nRST,
            enCnt   => cable_enCnt, -- De cable interno a entrada
            addr_rd => addr_rd
        );

    Inst_Register: Register_Ctrl
        port map (
            clk100 => clk100,
            nRST   => nRST,
            enCnt  => cable_start, -- De cable interno a entrada
            START  => START
        );

end Structural;