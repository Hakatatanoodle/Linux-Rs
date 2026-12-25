2026 dec 24 Thursday 

today i am trying to build a toolchain for this project. Apparently its a list of tools or software use to build your project , where the output of one tool is given as input for other tool . 

freestanding - means your code runs without any operating system underneath it
kernel ELF - the compiled OS kernel is packaged in the ELF ( Executable and Linkable Format ) binary container.  

Our toolchain, v1
Layer	Tool	Purpose
Main language	Rust	Kernel implementation
Compiler	Pinned Rust Nightly	Compile freestanding code
Build system	Cargo	Build and dependency management
Rust libraries	core + compiler_builtins	Essential runtime support without std
Target	Custom i386 target JSON	32-bit, bare-metal x86
Linker	rust-lld	Produce the kernel ELF
Assembler	GNU as (--32)	Low-level x86 assembly
Emulator	QEMU	Simulate the PC and BIOS
Debugger	GDB	Inspect registers, memory, execution
Binary tools	GNU readelf, objdump, nm	Inspect and verify compiled artifacts

Toolchain baseline so far
Component	Version
Rust / Cargo	1.103.0 Nightly
LLVM	23.1.8
rust-lld	23.1.8
GNU Binutils	2.42
QEMU	8.2.2
GDB	15.1