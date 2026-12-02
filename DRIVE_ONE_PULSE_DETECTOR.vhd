-- Copyright (c) 2026 takeRu0x5569
-- This software is released under the MIT License.
---------------------------------------------------------------------
-- Document : 
-- Module   :One pulse(CLK/DIR) detector.
---------------------------------------------------------------------
-- One pulse(CLK/DIR)信号からカウンタUP/DOWNを生成する
library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_arith.all;
use ieee.std_logic_unsigned.all;
use work.pkgTYPEDEF.all;

entity DRIVE_ONE_PULSE_DETECTOR is
    port(
    i_CLK           :in  std_logic;
    i_RST_p         :in  std_logic;
    i_DRV_CLK       :in  std_logic;
    i_DRV_DIR       :in  std_logic;
    o_DRV_CLK       :out std_logic;
    o_DRV_DIR       :out std_logic;
    o_UP_p          :out std_logic;
    o_DOWN_p        :out std_logic
    );
end entity;

architecture RTL of DRIVE_ONE_PULSE_DETECTOR is
begin
--エッジ検出
u_EDGE_DETECT : entity work.EDGE_DETECT
port map
(i_CLK      =>i_CLK
,i_RST_p    =>i_RST_p
,i_PORT     =>i_DRV_CLK
,o_PORT     =>
,o_RISE_p   =>
,o_FALL_p   =>
);

end architecture;

