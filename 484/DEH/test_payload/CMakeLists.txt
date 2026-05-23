set(SOURCES
    start.S
    main.c
    ../lv2/src/libc.S
    ../lv2/src/memory.S
    ../lv2/src/io.S
    ../lv2/src/thread.S
)

add_executable(test_payload ${SOURCES})
set_target_properties(test_payload PROPERTIES OUTPUT_NAME "payload" SUFFIX ".elf")

target_include_directories(test_payload PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}/../lv2/include
    ${CMAKE_CURRENT_SOURCE_DIR}/../lv1/include
    ${CMAKE_CURRENT_SOURCE_DIR}/../debug/include
    ${PS3DEV}/ppu/ppu/include
)

target_compile_options(test_payload PRIVATE
    -ffunction-sections
    -fdata-sections
    #-Os - Broken on PS3DK currently
    -m64
    -fno-builtin
    -fno-exceptions
    -Wall
    -DLV2
    -DFIRMWARE_4_84DEH
    -ffreestanding
    --std=c2x
)

set(LINKER_SCRIPT "${CMAKE_CURRENT_SOURCE_DIR}/payload.ld")

target_link_options(test_payload PRIVATE
    -T${LINKER_SCRIPT}
    -nostartfiles
    -nostdlib
    -nodefaultlibs
    -Wl,-static
    -Wl,-s
    -Wl,--gc-sections
)

set_target_properties(test_payload PROPERTIES LINK_DEPENDS "${LINKER_SCRIPT}")

add_custom_command(TARGET test_payload POST_BUILD
    COMMAND ${CMAKE_OBJCOPY} -O binary $<TARGET_FILE:test_payload>
            ${CMAKE_CURRENT_BINARY_DIR}/payload.bin
    COMMENT "objcopy -> payload.bin"
)
