cmake_minimum_required(VERSION 3.20)
project(syscall_hooks C ASM)

set(SOURCES
    start.S
    main.c
    utilities.c
    sc_info.c
    sc_handler.c
    sc_writer.c
    sc_pool.c
    sc_sys_hid.c
    sc_sys_config.c
    sc_sys_event_queue.c
    sc_sys_net.c
    sc_sys_uart.c
    ../lv2/src/usb.S
    ../lv2/src/patch.S
    ../lv2/src/interrupt.S
    ../lv2/src/interrupt_c.c
    ../lv2/src/io.S
    ../lv2/src/libc.S
    ../lv2/src/libc_c.c
    ../lv2/src/memory.S
    ../lv2/src/memory_c.c
    ../lv2/src/thread.S
    ../lv2/src/thread_c.c
    ../lv2/src/process.S
    ../lv2/src/synchronization.S
    ../lv2/src/modules.S
    ../lv2/src/modules_c.c
    ../lv2/src/storage.S
    ../lv2/src/object.S
    ../lv2/src/security.S
    ../lv2/src/time.S
    ../lv2/src/hid.S
    ../lv2/src/pad.c
    ../lv2/src/syscall.S
    ../lv1/src/hvcall.S
)

add_executable(syscall_hooks ${SOURCES})
set_target_properties(syscall_hooks PROPERTIES SUFFIX ".elf")

target_include_directories(syscall_hooks PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}/../lv2/include
    ${CMAKE_CURRENT_SOURCE_DIR}/../lv1/include
    ${PS3DEV}/ppu/ppu/include
)

target_compile_options(syscall_hooks PRIVATE
    -m64
    -fno-builtin
    -fno-exceptions
    -Wall
    -DLV2
    -DFIRMWARE_4_84DEH
    -ffreestanding
    --std=c2x
    -fgnu89-inline
    -O2
    -g3
)

set(LINKER_SCRIPT "${CMAKE_CURRENT_SOURCE_DIR}/syscall_hooks.ld")

target_link_options(syscall_hooks PRIVATE
    -T${LINKER_SCRIPT}
    -nostartfiles
    -nostdlib
    -nodefaultlibs
    -mbig-endian
    -Wl,-static
    -Wl,-g
)

set_target_properties(syscall_hooks PROPERTIES LINK_DEPENDS "${LINKER_SCRIPT}")

set(ELF_FILE "$<TARGET_FILE:syscall_hooks>")
set(BIN_FILE "${CMAKE_CURRENT_BINARY_DIR}/syscall_hooks.bin")
set(LST_FILE "${CMAKE_CURRENT_BINARY_DIR}/syscall_hooks.lst")

add_custom_command(TARGET syscall_hooks POST_BUILD
    COMMAND ${CMAKE_OBJCOPY} -O binary ${ELF_FILE} ${BIN_FILE}
    COMMENT "objcopy -> syscall_hooks.bin"
)

add_custom_command(TARGET syscall_hooks POST_BUILD
    COMMAND ${CMAKE_COMMAND}
        "-DOBJDUMP=${CMAKE_OBJDUMP}"
        "-DELF=${ELF_FILE}"
        "-DLST=${LST_FILE}"
        -P "${CMAKE_SOURCE_DIR}/cmake/generate_lst.cmake"
    COMMENT "objdump -> syscall_hooks.lst"
)
