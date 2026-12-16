--
-- TN20K C64 top-level smoke testbench
--

library ieee;
use ieee.std_logic_1164.all;

entity c64_tb is
end entity;

architecture sim of c64_tb is
  constant CLKPERIOD_27MHz : time := 37.037 ns;

  signal tmds_clk_n : std_logic;
  signal tmds_clk_p : std_logic;
  signal tmds_d_n   : std_logic_vector(2 downto 0);
  signal tmds_d_p   : std_logic_vector(2 downto 0);
  signal clk_ref    : std_logic := '0';
  signal reset      : std_logic := '0';
  signal io         : std_logic_vector(5 downto 0) := (others => 'H');
  signal spare      : std_logic_vector(5 downto 0) := (others => 'H');
  signal sd_cmd     : std_logic := 'Z';
  signal sd_dat     : std_logic_vector(3 downto 0) := (others => 'Z');
  signal sdram_dq   : std_logic_vector(31 downto 0) := (others => 'Z');
  signal mspi_di    : std_logic := 'Z';
  signal mspi_hold  : std_logic := 'Z';
  signal mspi_wp    : std_logic := 'Z';
  signal mspi_do    : std_logic := 'Z';
begin
  dut : entity work.c64nano_top
    port map (
      clk_in              => clk_ref,
      reset               => reset,
      user                => '1',
      leds_n              => open,
      io                  => io,
      ext_drive_interface => open,
      uart_rx             => '1',
      bl616_mon_tx        => open,
      pmod_companion_din  => '1',
      pmod_companion_dout => open,
      pmod_companion_ss   => '1',
      pmod_companion_clk  => '0',
      pmod_companion_intn => open,
      spi_sclk            => '0',
      spi_csn             => '1',
      spi_dir             => open,
      spi_dat             => '1',
      spi_irqn            => open,
      tmds_clk_n          => tmds_clk_n,
      tmds_clk_p          => tmds_clk_p,
      tmds_d_n            => tmds_d_n,
      tmds_d_p            => tmds_d_p,
      sd_clk              => open,
      sd_cmd              => sd_cmd,
      sd_dat              => sd_dat,
      ws2812              => open,
      O_sdram_clk         => open,
      O_sdram_cke         => open,
      O_sdram_cs_n        => open,
      O_sdram_cas_n       => open,
      O_sdram_ras_n        => open,
      O_sdram_wen_n       => open,
      IO_sdram_dq         => sdram_dq,
      O_sdram_addr        => open,
      O_sdram_ba          => open,
      O_sdram_dqm         => open,
      spare               => spare,
      midi_rx             => '1',
      midi_tx             => open,
      mspi_cs             => open,
      mspi_clk            => open,
      mspi_di             => mspi_di,
      mspi_hold           => mspi_hold,
      mspi_wp             => mspi_wp,
      mspi_do             => mspi_do
    );

  clk_gen : process
  begin
    clk_ref <= '0';
    wait for CLKPERIOD_27MHz / 2;
    clk_ref <= '1';
    wait for CLKPERIOD_27MHz - (CLKPERIOD_27MHz / 2);
  end process;

  reset_gen : process
  begin
    reset <= '0';
    wait for 100 ns;
    reset <= '1';
    wait;
  end process;
end architecture;
