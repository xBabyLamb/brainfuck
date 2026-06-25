# Basic BrainFuck Interpreter Written in zig

## Operation Supported by Interpreter

     >	increment pointer
     <	decrement pointer
     +	increment value at pointer
     -	decrement value at pointer
     [	begin loop (continues while value at pointer is non-zero)
     ]	end loop
     .	print value at pointer to output as a character
     ,	read one character from input into value at pointer
     #	display debugging info

# To Build the Project
 ## Requirements - Zig 0.16
 ## Build Step -  zig build

