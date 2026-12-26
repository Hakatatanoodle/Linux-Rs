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


dec 25 Friday 

Good friday but bad coding huh , lets learn some low level rust 
lets first start with basic , functions 
A rust function has : 
    a  name 
    optional parameters
    optional return type 
    a body  
just normal stuff right , now comes the fun part : 
no_std  : 
    syntax : #![no_std]
    This is a crate level attribute(applies to the whole file/crate) that tells the compiler to skip linking the std library , since we are working to build the OS .

no_main : 
    syntax : #![no_main]
    Now this is kind of straight forward with its name , its similar to no_std and it prevents the compiler from generating a standard entry point which is main() in case of Rust  , but this explicitely requires the programmer (ME) to define my own entry point , which is going to be the startup_32 . 


no_mangle : 
    syntax : #[no_mangle] or #[unsafe(no_mangle)]
    Rust mangles functions name - mangling is like adding extra information to your name (Yochan,20,0). Now no_mangle disables this mangling entierly and exports the item as global symbol. (making it callable from other languages like C)
    The caveat is its unsafe since using this could collide with symbols in other libraries causing undefined behaviour. 


extern "C":
    This tells the compiler to use Standard C ABI instead of Rust's internal ABI . Now if you are wondering what ABI is - go find yourself , why are you making me do all the work  ? 


dec 26 , saturday 

Apparently the notes i made about no_std , no_main , no_mangle doesnt exactlly give you the exact definitions , and you should check yourself before you trust a developer who doesnt know what he is doing . Still I am going to try write as accurate as possible and improve anything later if i found i have written something stupid . 

Now todays first learning , responsiblities : 
Component	Responsibility
Rust compiler	Produces machine code and symbols
Linker	Arranges sections and sets ELF entry address
Loader	Loads the executable and transfers control to its entry address

section in Rust :
    when Rust compiles your funciton is produces machine code and puts that code into an object file section . Section is like labeled containers , here are some sections : 
        .text -> contains executable instructions 
        .rodata -> contains read only data 
        .data -> contains initialised writable data 
        .bss -> contains uninitialized static data.

        Our linker script specifically looks for .text.startup_32 and keeps it at the beginning of the ELF.

After finally writing the source file (main.rs) , ran cargo build and it worked .  Then verified if the ELF entry point was correctly setup and everything worked . 


MP00 verification
Requirement	Actual result	Status
ELF format	ELF32	Pass
Architecture	Intel 80386	Pass
Endianness	Little endian	Pass
Executable type	EXEC	Pass
Entry address	0x00000000	Pass
startup_32 symbol	Global function, address 0x0	Pass
Function size	4 bytes	Pass

After all teh verification (some of them are not recorded here ) i did some cargo clean && cargo build --locked from the MP00 directory. This checks that a clean rebuild works with the lockfile.