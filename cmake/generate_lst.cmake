execute_process(
    COMMAND "${OBJDUMP}" -S -D "${ELF}"
    OUTPUT_FILE "${LST}"
)
