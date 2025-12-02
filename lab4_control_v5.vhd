-- lab4_control_v3.vhd

use work.bv_arithmetic.all;
use work.dlx_types.all;

-- This entity chops up a 32-bit word into the relevant component parts.
-- If a particular output is not used for a particular instruction type
-- that field is set to zero. The input from the decoder is the instruction
-- register. It operates in a purely combinational-logic mode. The controller
-- makes use of its outputs when appropriate, ignores them otherwise.
-- For R-type ALU instruction format in Figure 2.27, 
-- reg0p1 is labelled "rs" in Figure 2.27, regOp2 is labelled "rt", and
-- regDest is labelled "rd".
-- For I-type ALU instruction format in Figure 2.27
-- regOp1 is "rs" and regDest is "rt"

entity mips_decoder is
  
  port (
    instruction : in dlx_word;
    regOp1,regOp2,regDest: out register_index;
    alu_func: out func_code; 
    immediate: out half_word;
    opcode: out opcode_type   
  ); 
end mips_decoder;

architecture behavior of mips_decoder is
  mips_decode : process(instruction) is
  variable opcodeTemp : opcode_type;
  begin
        opcodeTemp := instruction(5 downto 0);
        opcode <= opcodeTemp
        -- R type (opcode 000000)
          if opcodeTemp == B"000000" then
            regOp1 <= instruction(10 downto 6);
            regOp2 <= instruction(15 downto 11);
            regDest <= instruction(19 downto 15);
            alu_func <= (31 downto 25);
          
        -- J type (Opcode 00001x)
          elsif opcodeTemp(5 downto 1) == B"00001" then
            immediate <= (31 downto 6);

        --Coprocessor instructions (opcode 0100xx)  not implementing
          elsif opcodeTemp(5 downto 2) == B"0100" then
            --do nothing
      
        -- I type (all opcodes except 000000, 00001x, and 0100xx)
          else then
            regOp1 <= instruction(10 downto 6);
            regOp2 <= instruction(15 downto 11);
            immediate <= (31 downto 16);


        end if;

  end process mips_decode;   

  end behavior;

use work.bv_arithmetic.all;
use work.dlx_types.all;

-- This entity controls the DLX processor. It is driven by the external
-- clock signal, and takes inputs from the decoder also. It drives the
-- input of every latch on the chip, and the control input to every
-- mux, as well as sending function codes
-- to the ALU and processing ALU error codes

entity mips_controller is
 
  port (
    opcode: in  opcode_type;
    alu_func: in func_code;
    clock: in bit; 
    aluA_mux: out bit;
    aluB_mux: out bit;
    alu_oper: out alu_operation_code;
    alu_signed: out bit; 
    write_mux: out bit;
    ir_clock: out bit;
    IM_clock: out bit; 
    pc_clock: out bit;
    npc_clock: out bit;
    imm_clock: out bit;
    alu_out_clock: out bit; 
    lmd_clock: out bit; 
    regA_clock,regB_clock: out bit;
    DM_clock: out bit;
    DM_readnotwrite: out bit;
    reg_clock: out bit;
    reg_readnotwrite: out bit;
    regA_index_mux: out bit; 
    equal_out: in bit;
    cond_out: out bit 
    );
    
end mips_controller;

architecture behavior of mips_controller is

begin  -- behavior

  behav: process(opcode,clock) is
     -- cuurent state of the machine 
     type state_type is range 1 to 5;                                
     variable state: state_type := 1;
   -- current instruction register (process-local)
   variable current_instruction: dlx_word := (others => '0');
   variable alu_func_trans : alu_operation_code;
  variable alu_output : dlx_word;
  begin                                
     if clock'event and clock = '1' then
       case state is 
         when 1 => --fetch cycle, use IM to get instruction (op code is bit 0-6)
		-- your code to set control signals for cycle 1 goes here
    --IR <-  InstructionMemory[PC] 
  
    --NPC <- PC + 4  (use the add4.vhd for this)

            state := 2;       
         when 2 => -- decode cycle, decode instruction and read from dlx_register
        --A <- Registers[rs]
        aluA_mux <- regFileProcess (read_notwrite,clock,regA,regB,data_in) ---FIXME and add aluB_mux as well
        --B <- Registers[rt] 
        --Imm <- sext(immediate field of IR)

            state := 3; 
         when 3 => -- execute cycle, use alu to do the operation

            -- R type (opcode 000000)
              if opcode == B"000000" then
                -- set alu_signed based on last bit of alu_oper
                alu_signed <- alu_oper(5);

                --ADD, ADDU
                  if alu_func(4 downto 0) == B"10000" then
                    alu_func_trans := B"0000";

                --SUB, SUBU
                  if alu_func(4 downto 0) == B"10001" then
                    alu_func_trans := B"0001";

                --MULT, MULTU
                  elsif alu_func(4 downto 0) == B"01100" then
                    alu_func_trans := B"0100";
                  
                --SLT, SLTU set less than
                elsif alu_func(4 downto 0) == B"10101" then
                    alu_func_trans := B"1011";
                
                --AND
                  elsif alu_func == B"100100" then
                    alu_func_trans := B"0010";
                    

                --OR
                  elsif alu_func == B"100101" then
                    alu_func_trans := B"0011";
                end if;

              alu_output := alu_behav((aluA_mux, aluB_mux,alu_func_trans,alu_signed));
            --J type (Opcode 00001x)                    not implementing yet
              elsif opcodeTemp(5 downto 1) == B"00001" then

            --Coprocessor instructions (opcode 0100xx)  not implementing
              elsif opcodeTemp(5 downto 2) == B"0100" then
                --do nothing

            -- I type (all opcodes except 000000, 00001x, and 0100xx)
              else then

                --ADDI

                --ANDI

                --LW

                --SW

            end if;
          
      
--  For memory reference operations: 
--     
--    ALU Output <- A + Imm  
--   
--  For register-register ALU operations: 
--     
--    ALU Output <- A func B 
--   
--  Where func is specified by the opcode and function code. For Register-immediate ALU 
--  operations:  
--   
--    ALU output <- A op Imm 
--   
--  Where op is specified by the opcode.   
--   
--  For conditional  branch instruction BEQ   (extra credit) you will need to implement an ALU 
--  function that multiplies the lower input by 4 before adding to the upper input, to compute the 
--  jump target address.  
--   
--    ALU output <- NPC + (Imm << 2)  
--    Zero <- (A == B)  
--   
--  For unconditional branch instructions the immediate is bits 0-25, and it is not multiplied by 4 
--  before using it as the jump target address. Implementing this instruction (extra credit only) 
--  requires modification of the datapath and interconnect files.  

            state := 4; 
         when 4 => -- memory cycle, 
 -- For load instruction:  
 --    
 --   LMD <- DataMemory[ALU output] 
 --  
 -- For store instruction:  
 --    
 --   DataMemory[ALU output] <- B 
 --  
 -- For all other instructions nothing happens in this cycle.  
 
            state := 5; 
         when 5 =>  -- write-back cycle
      --For ALU operations (reg-reg or reg-imm):  
 
      --  Registers[rd] <- ALU output 
      -- 
      --For Load:  
      --   
      --  Regs[rd] <- LMD  
      -- 
      --For all instructions  except taken branch 
      -- 
      --  PC  <- NPC 
      -- 
      --For  taken branch   
      -- 
      --  PC <- ALU output
            state := 1; 
         when others => null;
       end case;
     else
       if clock'event and clock = '0' then 
		-- code to reset all the signals at the end of a cyle goes here
       end if;
       
     end if;
  end process behav;                                 

end behavior;






