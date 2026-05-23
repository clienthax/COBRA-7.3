set(LV2_SOURCES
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
    ../lv1/src/stor.c
    ../lv1/src/device.c
)

set(STAGE2_SOURCES
    start.S
    ps3mapi_core.c
    main.c
    crypto.c
    modulespatch.c
    config.c
    drm.c
    psp_s.S
    mappath.c
    storage_ext.c
    region.c
    psp.c
    cobra.c
    permissions.c
    sm_ext.c
)

set(COMMON_INCLUDE_DIRS
    ${CMAKE_CURRENT_SOURCE_DIR}/../lv2/include
    ${CMAKE_CURRENT_SOURCE_DIR}/../lv1/include
    ${CMAKE_CURRENT_SOURCE_DIR}/../cryptcode/include
    ${CMAKE_CURRENT_SOURCE_DIR}/../debug/include
    ${PS3DEV}/ppu/ppu/include
)

set(COMMON_COMPILE_OPTIONS
    -ffunction-sections
    -fdata-sections
    #-Os - Broken on PS3DK currently
    -m64
    -fno-builtin
    -fno-exceptions
    -Wall
    -Wno-strict-aliasing
    -Wno-multichar
    -DLV2
    -DFIRMWARE_4_84DEH
    -DCFW
    -DUSE_LV1_PEEK_POKE
    -ffreestanding
    --std=c2x
)

set(LINKER_SCRIPT "${CMAKE_CURRENT_SOURCE_DIR}/stage2.ld")

set(COMMON_LINK_OPTIONS
    -T${LINKER_SCRIPT}
    -nostartfiles
    -nostdlib
    -nodefaultlibs
    -Wl,-static
    -Wl,--gc-sections
)

# --- Release ---
add_executable(stage2_release ${STAGE2_SOURCES} ${LV2_SOURCES})
set_target_properties(stage2_release PROPERTIES OUTPUT_NAME "stage2" SUFFIX ".deh.release")
target_include_directories(stage2_release PRIVATE ${COMMON_INCLUDE_DIRS})
target_compile_options(stage2_release PRIVATE ${COMMON_COMPILE_OPTIONS})
target_link_options(stage2_release PRIVATE ${COMMON_LINK_OPTIONS} -Wl,-Map=stage2_release.map)
set_target_properties(stage2_release PROPERTIES LINK_DEPENDS "${LINKER_SCRIPT}")

add_custom_command(TARGET stage2_release POST_BUILD
    COMMAND ${CMAKE_OBJCOPY} -O binary $<TARGET_FILE:stage2_release>
            ${CMAKE_CURRENT_BINARY_DIR}/stage2.deh.release
    COMMENT "objcopy -> stage2.deh.release"
)

# --- Debug ---
add_executable(stage2_debug
    ${STAGE2_SOURCES}
    ${LV2_SOURCES}
    syscall_hook.c
    laboratory.c
    ../debug/src/debug.c
    ../debug/src/printf.c
    ../debug/src/debug_util.c
)
set_target_properties(stage2_debug PROPERTIES OUTPUT_NAME "stage2" SUFFIX ".deh.debug")
target_include_directories(stage2_debug PRIVATE ${COMMON_INCLUDE_DIRS})
target_compile_options(stage2_debug PRIVATE ${COMMON_COMPILE_OPTIONS} -DDEBUG -DTEST)
target_link_options(stage2_debug PRIVATE ${COMMON_LINK_OPTIONS} -Wl,-Map=stage2_debug.map)
set_target_properties(stage2_debug PROPERTIES LINK_DEPENDS "${LINKER_SCRIPT}")

add_custom_command(TARGET stage2_debug POST_BUILD
    COMMAND ${CMAKE_OBJCOPY} -O binary $<TARGET_FILE:stage2_debug>
            ${CMAKE_CURRENT_BINARY_DIR}/stage2.deh.debug
    COMMENT "objcopy -> stage2.deh.debug"
)
