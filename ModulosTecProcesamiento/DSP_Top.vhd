----------------------------------------------------------------------------------
-- Company: Universidad Rey Juan Carlos
-- Engineer: Jorge Flores y Javier Gomez 
-- 
-- Create Date: 08.12.2026 15:05:57
-- Design Name: 
-- Module Name: DSP_Top - Behavioral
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

entity DSP_Top is
    port (
        clk200       : in  STD_LOGIC;
        nRST         : in  STD_LOGIC;
        sample_live  : in  STD_LOGIC_VECTOR(11 downto 0);
        sample_valid : in  STD_LOGIC;
        dc_offset    : in  STD_LOGIC_VECTOR(11 downto 0);
        mav_out      : out STD_LOGIC_VECTOR(11 downto 0);
        mav_ready    : out STD_LOGIC;
        period_ticks : out STD_LOGIC_VECTOR(31 downto 0);
        freq_valid   : out STD_LOGIC
    );
end DSP_Top;

architecture Behavioral of DSP_Top is
    component MAV_Calc is
        port (
            clk200       : in  STD_LOGIC;
            nRST         : in  STD_LOGIC;
            sample_live  : in  STD_LOGIC_VECTOR(11 downto 0);
            sample_valid : in  STD_LOGIC;
            dc_offset    : in  STD_LOGIC_VECTOR(11 downto 0);
            mav_out      : out STD_LOGIC_VECTOR(11 downto 0);
            mav_ready    : out STD_LOGIC
        );
    end component;

    component FreqMeter is
        port (
            clk200       : in  STD_LOGIC;
            nRST         : in  STD_LOGIC;
            sample_live  : in  STD_LOGIC_VECTOR(11 downto 0);
            sample_valid : in  STD_LOGIC;
            period_ticks : out STD_LOGIC_VECTOR(31 downto 0);
            freq_valid   : out STD_LOGIC
        );
    end component;
begin
    Inst_MAV : MAV_Calc
        port map (
            clk200       => clk200,
            nRST         => nRST,
            sample_live  => sample_live,
            sample_valid => sample_valid,
            dc_offset    => dc_offset,
            mav_out      => mav_out,
            mav_ready    => mav_ready
        );

    Inst_FreqMeter : FreqMeter
        port map (
            clk200       => clk200,
            nRST         => nRST,
            sample_live  => sample_live,
            sample_valid => sample_valid,
            period_ticks => period_ticks,
            freq_valid   => freq_valid
        );
end Behavioral;
