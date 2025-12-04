use work.dlx_types.all; 
use work.bv_arithmetic.all;  


architecture behavior of sign_extend is
begin
		signExtendProcess : process(input, signed) is
		begin
			output <= bv_sext(input, 32) after 5 ns;
		end process signExtendProcess;
end architecture behavior;
-- use bv_sext