# lv2gen is a host utility — compile with the native gcc, not ppu-gcc
set(LV2GEN_EXE "${CMAKE_CURRENT_BINARY_DIR}/lv2gen.exe")

add_custom_target(lv2gen ALL
    COMMAND gcc -Wall --std=c2x -I"${CMAKE_CURRENT_SOURCE_DIR}"
            -o "${LV2GEN_EXE}" "${CMAKE_CURRENT_SOURCE_DIR}/main.c" -lstdc++
    BYPRODUCTS "${LV2GEN_EXE}"
    DEPENDS "${CMAKE_CURRENT_SOURCE_DIR}/main.c"
    COMMENT "Building host tool lv2gen"
)

set(LV2GEN_EXECUTABLE "${LV2GEN_EXE}" CACHE INTERNAL "Path to lv2gen host tool")
set(LV2GEN_KERNEL     "${CMAKE_CURRENT_SOURCE_DIR}/lv2_kernel.self" CACHE INTERNAL "Path to lv2_kernel.self template")
