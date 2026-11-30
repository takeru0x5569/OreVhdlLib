-- Copyright (c) 2026 takeRu0x5569
-- This software is released under the MIT License.
---------------------------------------------------------------------
-- Document : 
---------------------------------------------------------------------
-- 可変周期の連続トリガ生成
-- 
---------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity FLEX_CONTINUOUS_TRG_GEN is
    generic(
    BIT_WIDTH      :integer :=16;  --カウンタのビット幅
    INIT_CYCLE     :integer :=10  --Trigger period by clock cycle(クロックサイクル数)
    );
    port(
    i_CLK           :in  std_logic;
    i_RST_p         :in  std_logic;
    i_START_p       :in  std_logic;--Start trigger (1shot)
    i_STOP_p        :in  std_logic;--Stop trigger (1shot)
    i_TICK_CYCLE    :in  std_logic_vector(BIT_WIDTH-1 downto 0);  --Trigger period by clock cycle(クロックサイクル数)
    o_BUSY_h        :out std_logic;--
    o_TICK_TRG_p    :out std_logic
    );
end entity;

architecture RTL of FLEX_CONTINUOUS_TRG_GEN is
    signal   counter      :std_logic_vector(BIT_WIDTH-1 downto 0):=std_logic_vector(to_unsigned(INIT_CYCLE,BIT_WIDTH));
    signal   count_ena    :std_logic;
    signal   fix_count    :std_logic;
begin----------------------------------------------------------------------

fix_count <= '1' when counter = (counter'range => '0') else '0';

--定周期ダウンカウンタ
process(i_CLK,i_RST_p)begin
    if(i_RST_p='1')then
        counter     <= (others => '0');
    elsif(rising_edge(i_CLK))then
        if(count_ena='1')then
            if(counter = (counter'range => '0'))then
                counter <= i_TICK_CYCLE;
            else
                counter <= std_logic_vector(unsigned(counter)-1);
            end if;
        else
            counter <= (others => '0');
        end if;
    end if;
end process;
--カウントイネーブル
process(i_CLK,i_RST_p)begin
    if(i_RST_p='1')then
        count_ena   <= '0';
    elsif(rising_edge(i_CLK))then
        if(i_STOP_p='1')then
            count_ena <= '0';
        elsif(i_START_p='1')then
            count_ena   <= '1';
        end if;
    end if;
end process;
--出力：サブModuleでしか使用しないので、FF出してない
o_BUSY_h        <= count_ena;
o_TICK_TRG_p    <= fix_count;

end architecture;
