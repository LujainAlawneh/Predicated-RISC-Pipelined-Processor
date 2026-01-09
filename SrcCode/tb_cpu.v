module tb_cpu; 
 
  reg clk;
  reg rst;

  CPU dut (.clk(clk), .rst(rst));

  initial begin clk=0; forever #5 clk=~clk; end

  initial begin
    $dumpfile("cpu_wave.vcd");
    $dumpvars(0, tb_cpu);
  end

  initial begin
    rst=1;
    #25 rst=0;
    #500 $finish;
  end

  // print per cycle
  always @(posedge clk) begin
    if (!rst) begin
      $display("\n================ CYCLE @ %0t ================", $time);

      // FETCH 
      $display("IF : pc_reg=%0d  instr=0x%08h | pcSrc_raw=%b pcSrc_gated=%b | Kill_raw=%b Kill_gated=%b",
        dut.pc_reg_dbg, dut.instr_dbg,
        dut.pcSrc_raw_dbg, dut.pcSrc_gated_dbg,
        dut.Kill_raw_dbg, dut.Kill_gated_dbg
      );

      // IF/ID
      $display("IF/ID: pc_IFID=%0d  instr_IFID=0x%08h", dut.pc_IFID, dut.instr_IFID);

      // DECODE (fields + predicate)
      $display("ID : opcode=%0d Rs=%0d Rt=%0d Rp=%0d Rd=%0d | Rt_src=%0d Rd_eff=%0d | isRp=%b RpVal(==0)=%b",
        dut.OpCode_dbg, dut.Rs_dbg, dut.Rt_dbg, dut.Rp_dbg, dut.Rd_dbg,
        dut.Rt_src_dbg, dut.Rd_eff_dbg,
        dut.isRp_ID, dut.Rp_Val_ID
      );

      // Regfile values (before fwd + after fwd )
      $display("ID RF: Rs_val=0x%08h Rt_val=0x%08h Rp_val=0x%08h",
        dut.Rs_val_dbg, dut.Rt_val_dbg, dut.Rp_val_dbg);
      $display("ID FWD: ForwardA=%b ForwardB=%b ForwardP=%b | BusA=0x%08h BusB=0x%08h BusP=0x%08h",
        dut.ForwardA_dbg, dut.ForwardB_dbg, dut.ForwardP_dbg,
        dut.BusA_val_dbg, dut.BusB_val_dbg, dut.BusP_val_dbg
      );

      // ID control signals
      $display("ID CTRL: MR=%b MW=%b RW=%b RegDst=%b WBsel=%b ALUop=%b ImmExtSel=%b",
        dut.MemRead_ID_dbg, dut.MemWrite_ID_dbg, dut.RegWrite_ID_dbg,
        dut.RegDst_ID_dbg, dut.WBsel_ID_dbg, dut.ALUop_ID_dbg, dut.ImmExtSel_ID_dbg
      );

      // Stall/Bubble
      $display("STALL: stall=%b DisablePC=%b DisableIR=%b BubbleEX=%b",
        dut.stall, dut.DisablePC, dut.DisableIR, dut.BubbleEX
      );

      // EX stage inputs from ID/EX
      $display("ID/EX: A_ex=0x%08h B_ex=0x%08h Imm_ex=0x%08h NPC_ex=%0d Rd_ex=%0d | MR_ex=%b MW_ex=%b RW_ex=%b",
        dut.BusA_val_ex, dut.BusB_val_ex, dut.Imm_value_ex, dut.NPC_ex, dut.Rd_ex,
        dut.MemRead_ex, dut.MemWrite_ex, dut.RegWrite_ex
      );

      // MEM debug (stores)
      if (dut.mem_we_dbg) begin
        $display("MEM: STORE addr=0x%08h data=0x%08h", dut.mem_addr_dbg, dut.mem_wdata_dbg);
      end else begin
        $display("MEM: STORE none");
      end

      // WB debug
      $display("WB : RegWrite_raw=%b RegWrite_gated=%b Rd_WB=%0d WBData=0x%08h | RegDst_WB=%b | pred(MEM/WB): isRp=%b RpVal(==0)=%b",
        dut.RegWrite_WB_raw, dut.RegWr_WB_gated, dut.Rd_WB, dut.WBData,
        dut.RegDst_WB,
        dut.isRp_Mem, dut.RpVal_Mem
      );

      // Print when something actually changes
      if (dut.RegWr_WB_gated) begin
          if (!( !dut.RegDst_WB && (dut.Rd_WB == 5'd31) )) begin
            $display(">>> REG UPDATE: R%0d <= 0x%08h", dut.Rd_WB, dut.WBData);
          end else begin
            $display(">>> REG UPDATE BLOCKED: attempt to write R31 while RegDst_WB=0 (NOT CALL)");
          end
        end

      if (dut.mem_we_dbg)
        $display(">>> MEM UPDATE: M[0x%08h] <= 0x%08h", dut.mem_addr_dbg, dut.mem_wdata_dbg);

    end
  end

endmodule
