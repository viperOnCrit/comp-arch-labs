use work.dlx_types.all; 

architecture behavior of index_mux is
begin
	muxProcess : process(input_0,input_1,which) is
		begin
			if which = '1' then
				output <= input_1 after 5 ns;
			else
				output <= input_0 after 5 ns;
			end if;
		end process muxProcess;
end architecture behavior;