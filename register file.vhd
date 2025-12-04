use work.dlx_types.all;
use work.bv_arithmetic.all;


architecture behavior of regfile is
begin
	regFileProcess : process(read_notwrite,clock,regA,regB,data_in) is
	type dlx_matrix is array (0 to 31) of dlx_word;
	variable reg_matrix : dlx_matrix;
	begin
		if clock = '1' then
			if read_notwrite = '0' then --edit mode
				reg_matrix(bv_to_natural(regA)) := data_in;
			else      				-- read mode
				dataA_out <= reg_matrix(bv_to_natural(regA)) after 5 ns;
			end if;
			dataB_out <= reg_matrix(bv_to_natural(regB)) after 5 ns;
		end if;
	end process regFileProcess;
end architecture behavior; 