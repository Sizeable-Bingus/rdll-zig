# rdll-zig

A minimal copy-pasta of [0xTriboulet's rdll-rs](https://github.com/0xTriboulet/rdll-rs/) in Zig

## Usage
 - Import `rdll-zig.cna`
 - Place your udrl in `./loader/udrl.bin`
 - Build DLL : `zig build-lib -dynamic postex.zig -target x86_64-windows -O ReleaseSmall -femit-bin=./bin/postex.dll -fno-emit-implib`
 - Use `rdll-exec` and `rdll-read` commands from Beacon
 - Pipe name and file paths can be changed in their respecitive variables at the top of `rdll-zig.cna`
