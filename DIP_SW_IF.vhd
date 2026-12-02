-- Copyright (c) 2026 takeRu0x5569
-- This software is released under the MIT License.
---------------------------------------------------------------------
-- エンコーダ信号のグリッジ除去フィルタ
-- クロックは50MHz(20ns)
-- Encoderの最高周波数は4MHz(250ns)なので12.5サイクルで90度分は3サイクルしかないので、
-- 1サイクルグリッジだけ除去する
----------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_arith.all;
use ieee.std_logic_unsigned.all;

entity DIP_SW_IF is
    generic(
    BIT_WIDTH      :integer :=4;    --ビット幅 
    SAMPLE_CYCLE   :integer :=50    --サンプル周期
    );
    port(
    i_CLK           :in  std_logic;
    i_RST_p         :in  std_logic;
    i_DIP_SW        :in  std_logic_vector(BIT_WIDTH-1 downto 0);
    o_SYNC_SW       :out std_logic_vector(BIT_WIDTH-1 downto 0);
    o_TURN_ON_p     :out std_logic_vector(BIT_WIDTH-1 downto 0);
    o_TURN_OFF_p    :out std_logic_vector(BIT_WIDTH-1 downto 0)
    );
end entity;

architecture RTL of DIP_SW_IF is
    signal buf_ff1      :std_logic_vector(BIT_WIDTH-1 downto 0); --入力同期化バッファFF
    signal buf_ff2      :std_logic_vector(BIT_WIDTH-1 downto 0); --入力同期化バッファFF
    signal sample_trg_p :std_logic;
    signal sample_ff    :std_logic_vector(BIT_WIDTH-1 downto 0);
begin----------------------------------------------------
--サンプリング周期生成クロック分周
u_CLOCK_DIVIDER : entity work.CLOCK_DIVIDER
generic map
(DIVIDE_CYCLE => SAMPLE_CYCLE
)port map
(i_CLK      => i_CLK
,i_RST_p    => i_RST_p
,o_CLK_ENA_p=> sample_trg_p
);
--同期化２段FF
process(i_CLK) begin
    if(i_RST_p='1') then
        buf_ff1 <= (others=>'0');
        buf_ff2 <= (others=>'0');
    elsif( rising_edge( i_CLK) ) then
        buf_ff1 <=i_DIP_SW;
        buf_ff2 <=buf_ff1;
    end if;
end process;
--バウンス除去用定周期サンプリング
process(i_CLK) begin
    if(i_RST_p='1') then
        sample_ff <= (others=>'0');
    elsif( rising_edge( i_CLK) ) then
        if(sample_trg_p='1')then
            sample_ff <=buf_ff2;
        end if;
    end if;
end process;
--エッジ検出
GEN_EDGE_DET: for i in 0 to BIT_WIDTH-1 generate
    u_EDGE_DETECT : entity work.EDGE_DETECT
    port map
    (i_CLK      =>i_CLK
    ,i_RST_p    =>i_RST_p
    ,i_PORT     =>sample_ff(i)
    ,o_PORT     =>o_SYNC_SW(i)
    ,o_RISE_p   =>o_TURN_ON_p(i)
    ,o_FALL_p   =>o_TURN_OFF_p(i)
    );
end generate;

end architecture;
