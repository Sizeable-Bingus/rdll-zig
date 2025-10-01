const std = @import("std");
const win = std.os.windows;

extern "user32" fn MessageBoxA(hWnd: ?win.HWND, lpText: win.LPCSTR, lpCaption: win.LPCSTR, uType: win.UINT) callconv(.winapi) win.INT;
extern "kernel32" fn CreateNamedPipeA(lpName: win.LPCSTR, dwOpenMode: win.DWORD, dwPipeMode: win.DWORD, nMaxInstance: win.DWORD, nOutBufferSize: win.DWORD, nInBufferSIze: win.DWORD, nDefaultTimeOut: win.DWORD, lpSecurityAttributes: ?win.LPVOID) callconv(.winapi) win.HANDLE;
extern "kernel32" fn ConnectNamedPipe(hNamedPipe: win.HANDLE, lpOverlapped: ?win.LPVOID) callconv(.winapi) win.BOOL;

const DLL_PROCESS_ATTACH = 1;
const gPipeName = "\\\\.\\pipe\\A_LONG_PLACEHOLDER_TO_STOMP_THE_ACTUAL_PIPE_NAME";

const WriteOutputError = error{ PipeNotCreated, PipeNotConnected, NoBytesWritten } || win.WriteFileError;

fn writeOutput(str: []const u8) WriteOutputError!void {
    const hPipe = CreateNamedPipeA(gPipeName, win.PIPE_ACCESS_DUPLEX, win.PIPE_TYPE_BYTE, 1, 4096, 4096, 0, null);
    if (hPipe == win.INVALID_HANDLE_VALUE) return error.PipeNotCreated;

    const connected = ConnectNamedPipe(hPipe, null);
    if (connected == win.FALSE) return error.PipeNotConnected;

    const written = try win.WriteFile(hPipe, str, null);
    if (written == 0) return error.NoBytesWritten;

    _ = win.kernel32.FlushFileBuffers(hPipe);

    win.CloseHandle(hPipe);
}

fn dllMain() !void {
    _ = MessageBoxA(null, gPipeName, "B", 0);
    try writeOutput("bingus");
}

pub export fn _DllMainCRTStartup(_: win.HMODULE, ul_reason_for_call: win.DWORD, _: win.LPVOID) win.BOOL {
    switch (ul_reason_for_call) {
        DLL_PROCESS_ATTACH => {
            dllMain() catch {
                return win.TRUE;
            };
        },
        else => {},
    }
    return win.TRUE;
}
