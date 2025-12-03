-- dlx_datapath.vhd
-- alu needs to handle the signed bit
-- test that sext needs to handle the signed bit 


use work.dlx_types.all; 
use work.bv_arithmetic.all;  

entity alu is 
     port(operand1, operand2: in dlx_word; operation: in alu_operation_code;
          signed: in bit; 
          result: out dlx_word; error: out error_code); 
end  entity alu;

architecture behavior of alu is

begin  -- behavior

  alu_behav: process(operand1,operand2,operation,signed) is
     variable resultval: dlx_word;                                                  
     variable errorval : error_code;
     variable ovfl : boolean;                                                  
  begin
     case operation is
       when B"0000" =>                  -- add
		bv_add(operand1, operand2, resultval, ovfl);
		if ovfl then
			errorval := B"0001";
		else
			errorval := B"0000";
		end if;
       when B"0001" =>                  -- sub
		bv_sub(operand1, operand2, resultval, ovfl);
		if ovfl then
			errorval := B"0001";
		else
			errorval := B"0000";
		end if;
       when B"0010" =>                  -- and
		resultval := operand1 and operand2;
		errorval := B"0000";
       when B"0011" =>                  -- or
		resultval := operand1 or operand2;
		errorval := B"0000";
       when B"0100" =>                  -- mult
		bv_mult(operand1, operand2, resultval,ovfl);
		if ovfl then
			errorval := B"0001";
		else
			errorval := B"0000";
		end if;
		-- when B"1011" =>				--slt
		-- 	resultval := bv_lt(operand1,operand2);

		-- 	errorval := B"0000";
       when others =>
         errorval := B"0000";
         resultval := B"00000000000000000000000000000000"; 
     end case;
     error <= errorval after 5 ns;
     result <= resultval after 5 ns; 
  end process alu_behav; 
end behavior;
