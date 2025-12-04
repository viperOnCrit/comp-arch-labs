
architecture behavior of mips_equal is

begin  -- behavior

  alu_behav: process(input1, input2) is
  begin
    if input1 = input2 then
      output <= '1' after 5 ns;
    else
      output <= '0' after 5 ns;
    end if;
  end process alu_behav;
end behavior;