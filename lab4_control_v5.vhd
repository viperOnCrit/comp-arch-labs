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
  begin
  mips_decode: process(instruction) is
  begin
        opcode <= instruction(31 downto 26);
        -- R type (opcode 000000)
          if instruction(31 downto 26) = B"000000" then
            regOp1 <= instruction(25 downto 21);
            regOp2 <= instruction(20 downto 16);
            regDest <= instruction(15 downto 11);
            alu_func <= instruction(10 downto 0);
          
        -- J type (Opcode 00001x)
          elsif instruction(30 downto 26) = B"00001" then
            immediate <= B"0000000000000000";

        --Coprocessor instructions (opcode 0100xx)  not implementing
          elsif instruction(29 downto 26) = B"0100" then
            --do nothing
      
        -- I type (all opcodes except 000000, 00001x, and 0100xx)
          else
            regOp1 <= instruction(25 downto 21);
            regDest <= instruction(20 downto 16);
            immediate <= instruction(15 downto 0);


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
  variable alu_output : dlx_word; -- output from the alu
  begin                                
     if clock'event and clock = '1' then
       case state is 
         when 1 => --fetch cycle, use IM to get instruction (op code is bit 0-6)
		        -- your code to set control signals for cycle 1 goes here
            IM_clock <= '1' after  5 ns;
            npc_clock <= '1' after  5 ns;
            IR_clock <= '1' after  5 ns;
            state := 2;       
         when 2 => -- decode cycle, decode instruction and read from dlx_register
          
          regA_index_mux <= '0' after  5 ns;
          reg_readnotwrite <= '1' after  5 ns;
          reg_clock <= '1' after  5 ns;
          regA_clock <= '1' after  15 ns;
          regB_clock <= '1' after  15 ns;
          imm_clock <= '1' after  5 ns;

            state := 3; 
         when 3 => -- execute cycle, use alu to do the operation
          if opcode(5) = '1' then --checking for signed or unsigned
              alu_signed <= '1' after 5 ns;
          else
            alu_signed <= '0' after 5 ns;
          end if;
          
          -- R type (opcode 000000)
            if opcode = B"000000" then
              aluA_mux <= '0' after 5 ns;
              aluB_mux <= '1' after 5 ns;
              -- set alu_signed based on last bit of alu_oper
              alu_signed <= alu_func(5) after 5 ns;
          --ADD, ADDU
            if alu_func(5 downto 1) = B"10000" then
              alu_oper <= B"0000" after 5 ns;

          --SUB, SUBU
            elsif alu_func(5 downto 1) = B"10001" then
              alu_oper <= B"0001" after 5 ns;

          --MULT, MULTU
            elsif alu_func(5 downto 1) = B"01100" then
              alu_oper <= B"0100" after 5 ns;
              
          --SLT, SLTU set less than
            elsif alu_func(5 downto 1) = B"10101" then
                alu_oper <= B"1011" after 5 ns;
          --AND
            elsif alu_func(5 downto 0) = B"100100" then
              alu_oper <= B"0010" after 5 ns;
                
          --OR
            elsif alu_func(5 downto 0) = B"100101" then
              alu_oper <= B"0011" after 5 ns;
            end if;
          --J type (Opcode 00001x)                    not implementing
            elsif opcode(5 downto 1) = B"00001" then
              -- J-type not implemented: do nothing in execute cycle
            null;
          --Coprocessor instructions (opcode 0100xx)  not implementing
            elsif opcode(5 downto 2) = B"0100" then
              --do nothing
            null;
           -- I type (all opcodes except 000000, 00001x, and 0100xx)
            else
              aluA_mux <= '0' after 5 ns;
              aluB_mux <= '0' after 5 ns;
            --ADDI
              if opcode(5 downto 1) = B"10000" then
                alu_oper <= B"0000" after 5 ns;
            --ANDI                    
              elsif opcode = B"001100" then
                alu_oper <= B"0010" after 5 ns;
            --LW
                if opcode = B"100011" then
                  alu_oper <= B"0000" after 5 ns;
                end if;
            --SW
                if opcode = B"101011" then
                  alu_oper <= B"0000" after 5 ns;
                end if;
              end if;
            end if;
          alu_out_clock <= '1' after 30 ns;
        state := 4;
        when 4 => -- memory cycle,
          if  opcode = B"100011" then  -- load instruction:
            DM_readnotwrite <= '1' after 5 ns;
            DM_clock <= '1' after 5 ns;
            lmd_clock <= '1' after 25 ns;

          elsif opcode = B"101011" then  -- store instruction:
            DM_readnotwrite <= '0' after 5 ns;
            DM_clock <= '1' after 5 ns;
            lmd_clock <= '1' after 25 ns;
            end if;
          state := 5; 
        when 5 =>  -- write-back cycle
          --For ALU operations (reg-reg or reg-imm):  
          if (opcode = B"000000" and
            alu_func(5 downto 1) = B"00100") or opcode(5 downto 1) = B"00100" then
            write_mux <= '0' after 5 ns; -- set write_mux to 1 to write ALU output to reg
            reg_readnotwrite <= '0' after 5 ns; -- enable write to register file
          end if;
          --For Load:
          if opcode = B"100011" then
            write_mux <= '1' after 5 ns; -- set write_mux to 0 to write LMD to reg
            reg_readnotwrite <= '0' after 5 ns; -- enable write to register file
          end if;
          regA_index_mux <= '1' after 5 ns; -- select rt as destination register
          reg_clock <= '1' after 5 ns; -- enable register file clock
          pc_clock <= '1' after 5 ns; --incremenet PC
          cond_out <= '1' after 5 ns;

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

        aluA_mux <= '0';
        aluB_mux <= '0';
        alu_signed <= '0';
        write_mux <= '0';
        ir_clock <= '0';
        IM_clock <= '0';
        pc_clock <= '0';
        npc_clock <= '0';
        imm_clock <= '0';
        alu_out_clock <= '0';
        lmd_clock <= '0';
        regA_clock <= '0';
        regB_clock <= '0';
        DM_clock <= '0';
        DM_readnotwrite <= '0';
        reg_clock <= '0';
        reg_readnotwrite <= '0';
        regA_index_mux <= '0';
        cond_out <= '0';
       end if;
       
     end if;
  end process behav;                                 

end behavior;






