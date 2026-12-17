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
  signal user       : std_logic := '1';
  signal leds_n     : std_logic_vector(5 downto 0);
  signal io         : std_logic_vector(5 downto 0) := (others => 'H');
  signal ext_drive_interface : std_logic;
  signal uart_rx    : std_logic := '1';
  signal bl616_mon_tx : std_logic;
  signal pmod_companion_din : std_logic := '1';
  signal pmod_companion_dout : std_logic;
  signal pmod_companion_ss : std_logic := '1';
  signal pmod_companion_clk : std_logic := '0';
  signal pmod_companion_intn : std_logic;
  signal spi_sclk   : std_logic := '0';
  signal spi_csn    : std_logic := '1';
  signal spi_dir    : std_logic;
  signal spi_dat    : std_logic := '1';
  signal spi_irqn   : std_logic;
  signal spare      : std_logic_vector(5 downto 0) := (others => 'H');
  signal sd_clk     : std_logic;
  signal sd_cmd     : std_logic := 'Z';
  signal sd_dat     : std_logic_vector(3 downto 0) := (others => 'Z');
  signal ws2812     : std_logic;
  signal O_sdram_clk  : std_logic;
  signal O_sdram_cke  : std_logic;
  signal O_sdram_cs_n : std_logic;
  signal O_sdram_cas_n : std_logic;
  signal O_sdram_ras_n : std_logic;
  signal O_sdram_wen_n : std_logic;
  signal sdram_dq   : std_logic_vector(31 downto 0) := (others => 'Z');
  signal O_sdram_addr : std_logic_vector(10 downto 0);
  signal O_sdram_ba   : std_logic_vector(1 downto 0);
  signal O_sdram_dqm  : std_logic_vector(3 downto 0);
  signal midi_rx    : std_logic := '1';
  signal midi_tx    : std_logic;
  signal mspi_cs    : std_logic;
  signal mspi_clk   : std_logic;
  signal mspi_di    : std_logic := 'Z';
  signal mspi_hold  : std_logic := 'Z';
  signal mspi_wp    : std_logic := 'Z';
  signal mspi_do    : std_logic := 'Z';

  component sdram64_model is
    port (
      clk   : in std_logic;
      cke   : in std_logic;
      cs_n  : in std_logic;
      ras_n : in std_logic;
      cas_n : in std_logic;
      we_n  : in std_logic;
      addr  : in std_logic_vector(10 downto 0);
      ba    : in std_logic_vector(1 downto 0);
      dqm   : in std_logic_vector(3 downto 0);
      dq    : inout std_logic_vector(31 downto 0)
    );
  end component;
begin
  dut : entity work.c64nano_top
    port map (
      clk_in              => clk_ref,
      reset               => reset,
      user                => user,
      leds_n              => leds_n,
      io                  => io,
      ext_drive_interface => ext_drive_interface,
      uart_rx             => uart_rx,
      bl616_mon_tx        => bl616_mon_tx,
      pmod_companion_din  => pmod_companion_din,
      pmod_companion_dout => pmod_companion_dout,
      pmod_companion_ss   => pmod_companion_ss,
      pmod_companion_clk  => pmod_companion_clk,
      pmod_companion_intn => pmod_companion_intn,
      spi_sclk            => spi_sclk,
      spi_csn             => spi_csn,
      spi_dir             => spi_dir,
      spi_dat             => spi_dat,
      spi_irqn            => spi_irqn,
      tmds_clk_n          => tmds_clk_n,
      tmds_clk_p          => tmds_clk_p,
      tmds_d_n            => tmds_d_n,
      tmds_d_p            => tmds_d_p,
      sd_clk              => sd_clk,
      sd_cmd              => sd_cmd,
      sd_dat              => sd_dat,
      ws2812              => ws2812,
      O_sdram_clk         => O_sdram_clk,
      O_sdram_cke         => O_sdram_cke,
      O_sdram_cs_n        => O_sdram_cs_n,
      O_sdram_cas_n       => O_sdram_cas_n,
      O_sdram_ras_n       => O_sdram_ras_n,
      O_sdram_wen_n       => O_sdram_wen_n,
      IO_sdram_dq         => sdram_dq,
      O_sdram_addr        => O_sdram_addr,
      O_sdram_ba          => O_sdram_ba,
      O_sdram_dqm         => O_sdram_dqm,
      spare               => spare,
      midi_rx             => midi_rx,
      midi_tx             => midi_tx,
      mspi_cs             => mspi_cs,
      mspi_clk            => mspi_clk,
      mspi_di             => mspi_di,
      mspi_hold           => mspi_hold,
      mspi_wp             => mspi_wp,
      mspi_do             => mspi_do
    );

  sdram_model : sdram64_model
    port map (
      clk   => O_sdram_clk,
      cke   => O_sdram_cke,
      cs_n  => O_sdram_cs_n,
      ras_n => O_sdram_ras_n,
      cas_n => O_sdram_cas_n,
      we_n  => O_sdram_wen_n,
      addr  => O_sdram_addr,
      ba    => O_sdram_ba,
      dqm   => O_sdram_dqm,
      dq    => sdram_dq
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
