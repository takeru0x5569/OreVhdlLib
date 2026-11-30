-- Copyright (c) 2026 takeRu0x5569
-- This software is released under the MIT License.
---------------------------------------------------------------------
-- Document : 
---------------------------------------------------------------------
-- Up/Down Counter
-- offset binary format. Prohibited wrap-around.
---------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_arith.all;
use ieee.std_logic_unsigned.all;

entity UP_DOWN_COUNTER is
    generic(
    BIT_WIDTH       :integer :=8;  --カウンタBit幅
    INIT_VALUE      :std_logic_vector := "10000000"; --初期値
    UPPER_LIMIT     :std_logic_vector := "11111111"; --上限値
    LOWER_LIMIT     :std_logic_vector := "00000000"  --下限値
    );
    port(       
    i_CLK           :in  std_logic;
    i_RST_p         :in  std_logic;
    i_UP_p          :in  std_logic;--
    i_DOWN_p        :in  std_logic;--
    i_CLEAR_p       :in  std_logic;--カウンタクリア信号
    i_LOAD_p        :in  std_logic;--カウンタロード信号
    i_LOAD_VALUE    :in  std_logic_vector(BIT_WIDTH-1 downto 0);--ロード値
    o_COUNT         :out std_logic_vector(BIT_WIDTH-1 downto 0);--カウンタ出力
    o_LIMITED_UPPER :out std_logic;
    o_LIMITED_LOWER :out std_logic
    );
end entity;
architecture RTL of UP_DOWN_COUNTER is
    signal   counter       :std_logic_vector(BIT_WIDTH-1 downto 0):= (others => '0');
    signal   limited_upper :std_logic;
    signal   limited_lower :std_logic;
begin----------------------------------------------------------------------
--上限下限到達
limited_upper <= '1' when counter = UPPER_LIMIT else '0';
limited_lower <= '1' when counter = LOWER_LIMIT else '0';
--カウンタ
process(i_CLK,i_RST_p)begin
    if(i_RST_p='1')then
        counter <= INIT_VALUE;
    elsif(rising_edge(i_CLK))then
        if(i_CLEAR_p='1')then
            counter <= INIT_VALUE;
        elsif(i_LOAD_p='1')then
            counter <= i_LOAD_VALUE;
        elsif(i_UP_p='1')then
            if(limited_upper='0')then
                counter <= counter + 1;
            end if;
        elsif(i_DOWN_p='1')then
            if(limited_lower='0')then
                counter <= counter - 1;
            end if;
        end if;
    end if;
end process;
-- Output assignments
o_COUNT <= counter;
o_LIMITED_UPPER <= limited_upper;
o_LIMITED_LOWER <= limited_lower;
end architecture;