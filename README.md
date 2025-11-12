# Zig 0.15 standard stream polling

Clone this repo and run `zig build run`. This runs the "listener," which spawns
the "app" and polls its `stderr` stream and prints it to `stdout`.

Alternatively, run `zig build` and then manually run
`./zig-out/bin/poll-test-listener`.
