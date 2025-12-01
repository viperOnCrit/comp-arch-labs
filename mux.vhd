use work.dlx_types.all; 

entity mux is
	port (input_0,input_1 : in dlx_word; which: in bit;
		output: out dlx_word);
end entity mux;

architecture behavior of mux is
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