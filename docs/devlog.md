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


dec 27 sunday 

Decided to entierly change the learning plan , because i am overwhelmed by the amount of information that are being thrown at me , heres what i planeed (System i created ) : (prompt btw to chat)
    1. i want you to actually try to understand what my level of programming is , like what i understand and what i might need to know , how much experience i have
    2. after assesing me , based on that we treat every microproject as a real project , like for bootloader -if we have to we will divide it into phases , and learn each phase
    3. for phases - we will first learn concept (based on what i know and what i dont know and what i should know ) , then do experiments (not related to the implementations ) - after i understand the concept i try the implementation then fix any mistakes and do that until that phse is complete
    4. we do same for all phases until the project is complete
    5. and we keep doing this for months until we have our own kernel that i actually understand

I dont know if this version of learning is gonnna work or not but , i am gonna try it regardless

dec 28 Monday

Today apparently i am giving a test so that i can assess my actual level of understanding . Lets see what i get .   
completed two batches of question , got brutally humbeled . 3 batches of questions left , going to answer them tommorow , cause today sleeps wants to win the battle . 

dec 29 Tuesday 

- link_section influences which object-file section an item is placed in.
- A panic handler defines what happens when a panic occurs in a no_std application.
- extern "C" specifies C calling convention not ANSI C 

-my current skill map : 
    Domain	Current level
    C/C++ programming	Basic practical experience
    OOP	Good foundational understanding
    Data structures	Basic understanding
    Algorithms	Basic understanding
    Pointers and memory	Familiar, needs depth
    Rust fundamentals	Beginner, partially understood
    Ownership and borrowing	Basic understanding
    Binary and hexadecimal	Comfortable
    Bitwise operations	Significant gap
    Endianness	Needs practice
    CPU architecture	Beginner
    Assembly	Early beginner
    ELF and toolchain	Practical exposure, incomplete understanding
    Debugging	Basic practical experience

dec 30 Wednesday 

Real mode : Its related to some history , how 8086  processor had a different way of accessing memory and when 80286 and 80386 were introduced , those processor needed newer capabilites without breaking the old software .So x86 processors retained an environment compatible with that older model. We call it real-address mode, commonly shortened to real mode.

Wow , such a heart warming story , so whats the moral of the story ? , its that in real mode , cpu doesnt represent memory in one flat address , it uses two values : 
    - Segment: identifies a starting point for a region of memory.
    - Offset: identifies a position relative to that starting point.(Its how far you have traveled from the starting point)

    so address = segment:offset

so the CPU had to cacluate the address by doing : 
    Address  = (segment *16)+offset    

    eg : 0000:7C00

    Address = (0000*16)+7C00 = 

so , now comes the important question , why learn all this ? Because i am unemployed and because a conventional legacy BIOS loads a disk boot sector into RAM at physical address 0x7C00, then transfers execution to it.
    It commonly starts it using either:
    - CS:IP = 0000:7C00
    - CS:IP = 07C0:0000

    And apparently both point to the same physical location.

Heres the basic boot process at high level : 
Bios initalizes hardware and perform checks -> Bios selects a boot device and loads its bootsector ->after boot sector (512 bytes) is in RAM at 0x7C00 bios transfers control to our bootloader  