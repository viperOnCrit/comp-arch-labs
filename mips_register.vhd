-- The register should be sensitive to all inputs. If clock is one, the value present
-- at in_val should be copied to out_val . When clock goes to zero, the output
-- value is frozen until clock goes high again.

use work.dlx_types.all; 

entity mips_register is
	port(in_val: in dlx_word; clock: in bit; out_val: out
		dlx_word);
end entity mips_register;

architecture behavior of mips_register is
begin
	registerProcess : process(in_val,clock) is
	begin
		if clock = '1' then
			out_val <= in_val;
		end if;
	end process registerProcess;
end architecture behavior; 