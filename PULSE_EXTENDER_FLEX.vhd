-- Copyright (c) 2026 takeRu0x5569
-- This software is released under the MIT License.
---------------------------------------------------------------------
-- Document :
-- Module   :パルス伸張(可変)
---------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use ieee.std_logic_arith.all;
use ieee.std_logic_unsigned.all;
entity PULSE_EXTENDER_FLEX is
    generic(
    BIT_WIDTH    :integer := 4
    );    
    port (
    i_CLK           :in  std_logic;
    i_RST_p         :in  std_logic;
    i_EXTEND_CYCLE  :in  std_logic_vector(BIT_WIDTH-1 downto 0);--伸張カウント値
    i_SOURCE_PULSE_p:in  std_logic;
    o_EXTEND_PULSE_p:out std_logic
    );
end entity;

architecture RTL of PULSE_EXTENDER_FLEX is
    --constant COUNT_FULL :integer := EXTEND_CYCLE;
    signal pulse_count  :std_logic_vector(BIT_WIDTH-1 downto 0);
    signal pulse_ext    :std_logic;
begin

process(i_CLK,i_RST_p)begin
    if(i_RST_p='1')then
        pulse_count <= (others => '0');
        pulse_ext   <= '0';
    elsif(rising_edge(i_CLK))then
        if(i_SOURCE_PULSE_p='1')then
            pulse_count <= i_EXTEND_CYCLE; --伸張中に新しいパルスが来たら再度伸張するか、先行の伸張が短くなるか
            pulse_ext   <= '1';
        else
            if(pulse_count = conv_std_logic_vector(0, BIT_WIDTH))then
                pulse_count <= (others => '0');
                pulse_ext   <= '0';
            else
                pulse_count <= pulse_count - 1;
                pulse_ext   <= '1';
            end if;
        end if;
    end if;
end process;

o_EXTEND_PULSE_p <= pulse_ext;

end architecture;
