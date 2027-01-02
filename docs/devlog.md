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

dec 31 Thursday 

CS:IP - its basically a mechanism that tells the CPU where to fetch its instructions. A segment:offset pair that identifies the memory location of the next instruction the CPU will execute.
- CS (Code Segment): Provides the starting reference for the code segment.
- IP (Instruction Pointer): Provides the offset of the next instruction within that segment.

DS (Data Segment)
Data segment is another segment register for data addressing.In real mode, DS provides the segment portion of many ordinary memory accesses.So why are we sepearing CS and DS instead of just using one segment register for both ? Imagine our bootloader's instructions occupy one region of memory, while its variables occupy another.

Separating code and data gives the CPU distinct addressing references for these two jobs.

**jan 1 Friday 2027**

SS:SP(The stack)

We know that the Stack following LIFO and ESP holds an address(Points to the top of the stack to be precise). But the question is where does the CPU know the stack actually located in the first place ? 

SO -> SS : Stack segment , this provides the segment reference. While SP -> Stack Pointer provides the offset within that segment . Together SS:SP gives the current location  of the stack in real mode.

NOTE: I am wrong , SS:SP doesnt actualy locate the stack , it helps identify the top of the stack (not the actual stack , so if sp changes then the ss:sp value changes too. )

*PUSH*
Apparently a stack grows toward lower memory addresses. so say currently ESP points to : 0x1000 , and a memory address is pushed then the ESP shifts to 0x0FFE (assuming it shifts by 2 bytes).
    For a 16-bit PUSH:
    1. SP decreases by 2 bytes.
    2. The CPU stores the value at the new SS:SP location.

*POP* 
Just like Water is incomplete without fire and heaven is incomplete without hell , push is incomplete without pop. POP just does the opposite operation to pop. 
    1. It reads the 2-byte value at the current SS:SP 
    2. increases SP by 2 bytes

One important thing , pop doesnt necessarily remove the value from the RAM ,it simply moves the stack pointer , meaning the old value is no longer considerd a part of the active stack .

*BIOS to Bootloader handoff*

- This is going to be fun . Lets start by understanding what BIOS actually does.Think of BIOS as the machines startup manager , it performs hardware initialization , checks , selects a boot device and tries to load its boot sector.
For a conventional legacy BIOS boot:
1. BIOS selects a bootable device.
2. It reads the boot sector, conventionally 512 bytes.
3. It places that sector into RAM at physical address 0x7C00.
4. It transfers CPU execution to that loaded code.

BIOS doesn't execute the code directly from the disk. It loads it into RAM, then transfers control to it.

Without BIOS transferring control to Boot loader , the bootloader cant execute its instruciton since the instruction pointer will keep pointing at the BIOS code . When the transfer of control happens the CS:IP starts to fetch instruction from Bootloader (Since , bootloader is loaded at 7C00 )

Now there is an important nuance here, the BIOS doesnt necessarily hand us a perfectly prepared CPU environment.Many register values are not guaranteed to be initialized to values our program expects.


for eg , BIOS might say : 
"I the ultimate BIOS , choose you DS to be at 0x1234" , but our bootloader might say " Yayy  , finally i got the control now , let me ASSUME that DS is at 0x0000". This way your data accesses could end up looking in completely different memory locations.
So the bootloader must establish the environment it needs . 

**Jan 2 Saturday**

Now lets stop beating around the bush , and get to the point ,  what is the exact contract between bootloader and BIOS.

*What can our bootloader rely on?*

For a conventional legacy BIOS boot:
Property	What we can rely on
Boot sector location	Loaded at physical 0x7C00
CPU mode	16-bit real mode
Boot drive	BIOS provides its identifier in DL ( Here is DL is related to disk - it tells which disk the BIOS booted from - so basically : the identifier of the drive from which we booted. )
CS:IP	Can be 0000:7C00 or 07C0:0000
DS, ES	No guaranteed initial values
SS, SP	No guaranteed usable stack
FLAGS	Don't assume particular values


*CPU Capability vs Execution Mode*

Now this is kind of tripping me , we know Linux 0.0.1 was a 32-bit processor based , but our BIOS bootloader is executing a 16-bit environment. 

Its just your CPU can do both , yep thats the entier trick . 

A. CPU capability
The i386 physically supports:
- 32-bit registers.
- 32-bit arithmetic.
- 32-bit instructions.
- 32-bit addressing capabilities.
These are features of the processor itself.


B. Execution mode

The processor also has different operating modes.
For our current project, we're interested in real mode.
Real mode preserves the older 8086-compatible execution environment.
In real mode, the default operand size and address size are 16 bits.

Note : i386 can still execute 32-bit operations while in real mode.
So , what does operand size actually mean  ? It means how much data an instruction works with . 
    - 16-bit operand: works with 2 bytes of data.
    - 32-bit operand: works with 4 bytes of data.
    