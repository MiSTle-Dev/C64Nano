library ieee;
use ieee.std_logic_1164.all;

entity FIFO_SC_HS_Top is
  port (
    Data  : in  std_logic_vector(7 downto 0);
    Clk   : in  std_logic;
    WrEn  : in  std_logic;
    RdEn  : in  std_logic;
    Reset : in  std_logic;
    Q     : out std_logic_vector(7 downto 0);
    Empty : out std_logic;
    Full  : out std_logic
  );
end entity;

architecture sim of FIFO_SC_HS_Top is
  constant FIFO_DEPTH : positive := 2048;
  type memory_t is array (0 to FIFO_DEPTH - 1) of std_logic_vector(7 downto 0);

  signal memory    : memory_t := (others => (others => '0'));
  signal read_ptr  : natural range 0 to FIFO_DEPTH - 1 := 0;
  signal write_ptr : natural range 0 to FIFO_DEPTH - 1 := 0;
  signal used      : natural range 0 to FIFO_DEPTH := 0;
  signal q_reg     : std_logic_vector(7 downto 0) := (others => '0');
begin
  Q <= q_reg;
  Empty <= '1' when used = 0 else '0';
  Full <= '1' when used = FIFO_DEPTH else '0';

  process (Clk)
    variable do_read  : boolean;
    variable do_write : boolean;
  begin
    if rising_edge(Clk) then
      if Reset = '1' then
        read_ptr <= 0;
        write_ptr <= 0;
        used <= 0;
        q_reg <= (others => '0');
      else
        do_read := RdEn = '1' and used > 0;
        do_write := WrEn = '1' and (used < FIFO_DEPTH or do_read);

        if do_read then
          q_reg <= memory(read_ptr);
          if read_ptr = FIFO_DEPTH - 1 then
            read_ptr <= 0;
          else
            read_ptr <= read_ptr + 1;
          end if;
        end if;

        if do_write then
          memory(write_ptr) <= Data;
          if write_ptr = FIFO_DEPTH - 1 then
            write_ptr <= 0;
          else
            write_ptr <= write_ptr + 1;
          end if;
        end if;

        if do_write and not do_read then
          used <= used + 1;
        elsif do_read and not do_write then
          used <= used - 1;
        end if;
      end if;
    end if;
  end process;
end architecture;
