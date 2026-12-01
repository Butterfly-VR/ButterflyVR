# CMake toolchain file used when cross-compiling CMake-based dependencies
# (currently only boring-sys / BoringSSL) to x86_64-pc-windows-gnu.
# It is wired up through `.cargo/config.toml`.

set(CMAKE_SYSTEM_NAME Windows)
set(CMAKE_SYSTEM_PROCESSOR AMD64)

set(CMAKE_C_COMPILER x86_64-w64-mingw32-gcc)
set(CMAKE_CXX_COMPILER x86_64-w64-mingw32-g++)
set(CMAKE_RC_COMPILER x86_64-w64-mingw32-windres)

# BoringSSL's test tree pulls in google/benchmark, which sets
# THREADS_PREFER_PTHREAD_FLAG. MinGW accepts `-pthread`, so FindThreads caches
# that result and attaches `-pthread` to Threads::Threads as a compile option.
# libcrypto links Threads::Threads, so the flag also reaches its NASM sources,
# where NASM reads `-pthread` as `-p thread` (pre-include the file "thread")
# and fails with "unable to open include file `thread'".
# We only build the `ssl` and `crypto` targets, so skip the test tree.
set(BUILD_TESTING OFF CACHE BOOL "" FORCE)
