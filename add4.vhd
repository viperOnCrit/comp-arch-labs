use work.dlx_types.all; 
use work.bv_arithmetic.all;

entity add4 is
	port (input: in dlx_word; output: out dlx_word);
end entity add4;

architecture behavior of add4 is
begin

	add4Process : process(input) is
	begin
		output <= bv_addu(input, "00000000000000000000000000000100") after 5 ns;
	end process add4Process;
end architecture behavior; 
