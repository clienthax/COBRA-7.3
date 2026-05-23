cmake_minimum_required(VERSION 3.20)

set(CMAKE_SYSTEM_NAME Generic)
set(CMAKE_SYSTEM_PROCESSOR powerpc64-ps3-elf)

if(DEFINED ENV{PS3DK})
    set(PS3DK "$ENV{PS3DK}" CACHE PATH "PS3 development toolchain root")
elseif(NOT DEFINED PS3DK)
    print("PS3DK not set, get it here, https://github.com/FirebirdTA01/PS3DK")
    #set(PS3DK "${CMAKE_SOURCE_DIR}/toolchain" CACHE PATH "PS3 development toolchain root")
endif()

set(CMAKE_C_COMPILER   "${PS3DK}/ppu/bin/powerpc64-ps3-elf-gcc.exe")
set(CMAKE_CXX_COMPILER "${PS3DK}/ppu/bin/powerpc64-ps3-elf-g++.exe")
set(CMAKE_ASM_COMPILER "${PS3DK}/ppu/bin/powerpc64-ps3-elf-gcc.exe")

set(CMAKE_OBJCOPY "${PS3DK}/ppu/bin/powerpc64-ps3-elf-objcopy.exe")
set(CMAKE_OBJDUMP "${PS3DK}/ppu/bin/powerpc64-ps3-elf-objdump.exe")
set(CMAKE_AR      "${PS3DK}/ppu/bin/powerpc64-ps3-elf-ar.exe")
set(CMAKE_RANLIB  "${PS3DK}/ppu/bin/powerpc64-ps3-elf-ranlib.exe")
set(CMAKE_STRIP   "${PS3DK}/ppu/bin/powerpc64-ps3-elf-strip.exe")

# Cross-compiled output can't run on the host; ABI detection still works via ELF inspection
#set(CMAKE_C_COMPILER_WORKS   1 CACHE INTERNAL "")
#set(CMAKE_ASM_COMPILER_WORKS 1 CACHE INTERNAL "")
set(CMAKE_EXE_LINKER_FLAGS "-nostdlib" CACHE STRING "" FORCE)

set(SCETOOL_DIR "${CMAKE_SOURCE_DIR}/toolchain/scetool" CACHE PATH "Directory containing scetool.exe")

set(CMAKE_FIND_ROOT_PATH "${PS3DK}/ppu")
set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)

project(COBRA C ASM)

set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

add_subdirectory(484/DEH)
