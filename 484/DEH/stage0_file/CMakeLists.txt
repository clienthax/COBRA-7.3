set(SOURCES
    start_484E.S
    main.c
    ../lv2/src/libc.S
    ../lv2/src/memory.S
    ../lv2/src/io.S
    ../lv2/src/thread.S
    ../lv1/src/hvcall.S
)

add_executable(stage0 ${SOURCES})
set_target_properties(stage0 PROPERTIES OUTPUT_NAME "stage0_484E" SUFFIX ".elf")

target_include_directories(stage0 PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}/../lv2/include
    ${CMAKE_CURRENT_SOURCE_DIR}/../lv1/include
    ${CMAKE_CURRENT_SOURCE_DIR}/../debug/include
    ${PS3DEV}/ppu/ppu/include
)

target_compile_options(stage0 PRIVATE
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

set(LINKER_SCRIPT "${CMAKE_CURRENT_SOURCE_DIR}/stage0.ld")

target_link_options(stage0 PRIVATE
    -T${LINKER_SCRIPT}
    -nostartfiles
    -nostdlib
    -nodefaultlibs
    -Wl,-static
    -Wl,-s
    -Wl,--gc-sections
)

set_target_properties(stage0 PROPERTIES LINK_DEPENDS "${LINKER_SCRIPT}")

set(ELF_FILE  "$<TARGET_FILE:stage0>")
set(BIN_FILE  "${CMAKE_CURRENT_BINARY_DIR}/stage0_484E.bin")
set(KERN_OUT  "${CMAKE_CURRENT_BINARY_DIR}/lv2_kernel.self")
set(STAGE0_ADDR_CEX "0x2747C8")

add_custom_command(TARGET stage0 POST_BUILD
    COMMAND ${CMAKE_OBJCOPY} -O binary ${ELF_FILE} ${BIN_FILE}
    COMMENT "objcopy -> stage0_484E.bin"
)

add_custom_command(TARGET stage0 POST_BUILD
    COMMAND ${CMAKE_COMMAND} -E env
        "PATH=${SCETOOL_DIR}$<SEMICOLON>$ENV{PATH}"
        ${LV2GEN_EXECUTABLE} ${LV2GEN_KERNEL} ${BIN_FILE} ${STAGE0_ADDR_CEX} ${KERN_OUT}
    WORKING_DIRECTORY "${SCETOOL_DIR}"
    COMMENT "lv2gen -> lv2_kernel.self"
)

add_dependencies(stage0 lv2gen)
