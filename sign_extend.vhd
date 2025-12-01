use work.dlx_types.all; 
use work.bv_arithmetic.all;  

entity sign_extend is
	port (input: in half_word; output: out dlx_word);
end entity sign_extend;

architecture behavior of sign_extend is
begin
		signExtendProcess : process(input) is
		begin
			output <= bv_sext(input, 32) after 5 ns;
		end process signExtendProcess;
end architecture behavior;
-- use bv_sext