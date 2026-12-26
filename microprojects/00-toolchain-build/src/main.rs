#![no_std]
#![no_main]


//Here we are trying to declare that startup_32 is the starting point but guess what ? Thats not in our hands 
//the function that we are writing doesnt declare that its the starting point , the linker script does that by 
//ENTRY(startup_32), Your function provides that symbol that linker is looking for 
#[unsafe(no_mangle)]//No mangling and setting startup_32 as global symbol.
#[unsafe(link_section=".text.startup_32")]
pub extern "C" fn startup_32()->!{//This is the starting point that we are setting manually , here ! means never type or never return  
    loop{}
}


use core::panic::PanicInfo;//Importing panic info 
#[panic_handler]
fn panic(_: &PanicInfo)->!{
    loop{}
}