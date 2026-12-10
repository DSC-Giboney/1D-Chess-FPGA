.globl _start
_start:
    # Initialize stack pointer
    li sp, 0x1000

    # Call main
    call main

    li t0, 0x8000
    li t1, 0x5E3F5479 # dOnE
    sw t1, 0(t0)  # Update LED: DONE
done:
    j done

# ! WARNING:  The above can be no more than 31 bytes.  The ecall handler is defined as starting at 0x20


# Move to the 64-byte boundary (a little buffer for more in main)
.align 5
# Emulate the behavior of basic ecalls for I/O board
#   Calls for 0x150 - 0x156 at https://github.com/digital-logic-and-computer-design/vscode-riscv-venus-2
.text
.globl ecall_eh
ecall_eh:
  addi sp,sp, -16
  sw s0, 0(sp)
  sw s1, 4(sp)
  sw s2, 8(sp)
  sw s3, 12(sp)

  li s0, 0x8000

  li s1, 0x150
  bne a0,s1, ecall_eh_right_7segs
ecall_eh_leds:
  sw a1, 8(s0)
  j ecall_eh_end

ecall_eh_right_7segs:
  li s1, 0x152
  bne a0,s1, ecall_eh_left_7segs
  sw a1, 0(s0)
  j ecall_eh_end

ecall_eh_left_7segs:
  li s1, 0x154
  bne a0,s1, ecall_eh_buttons
  sw a1, 4(s0)
  j ecall_eh_end

ecall_eh_buttons:
  li s1, 0x156
  bne a0,s1, ecall_eh_readleds
  lw a0, 12(s0)
  j ecall_eh_end

ecall_eh_readleds:
  li s1, 0x151
  bne a0,s1, ecall_eh_readright_7segs
  lw a0, 8(s0)
  j ecall_eh_end

ecall_eh_readright_7segs:
  li s1, 0x153
  bne a0,s1, ecall_eh_readleft_7segs
  lw a0, 0(s0)
  j ecall_eh_end

ecall_eh_readleft_7segs:
  li s1, 0x155
  bne a0,s1, ecall_eh_end
  lw a0, 4(s0)

ecall_eh_end:
  lw s0, 0(sp)
  lw s1, 4(sp)
  lw s2, 8(sp)
  lw s3, 12(sp)
  addi sp,sp,16

  mret
  nop
