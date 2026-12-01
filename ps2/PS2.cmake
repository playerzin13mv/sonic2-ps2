# Plataforma PS2 para o RSDKv4 (copiado para rsdkv4/platforms/PS2.cmake pelo workflow)

set(PS2_PORTS "$ENV{PS2SDK}/ports")

add_executable(RetroEngine ${RETRO_FILES})

target_include_directories(RetroEngine PRIVATE
    "${PS2_PORTS}/include"
    "${PS2_PORTS}/include/SDL2"
)
target_link_directories(RetroEngine PRIVATE "${PS2_PORTS}/lib")

set(PS2_SDL2_CONFIG "${PS2_PORTS}/bin/sdl2-config")
if(EXISTS "${PS2_SDL2_CONFIG}")
    execute_process(COMMAND sh "${PS2_SDL2_CONFIG}" --libs
        OUTPUT_VARIABLE PS2_SDL2_LIBS OUTPUT_STRIP_TRAILING_WHITESPACE)
    execute_process(COMMAND sh "${PS2_SDL2_CONFIG}" --cflags
        OUTPUT_VARIABLE PS2_SDL2_CFLAGS OUTPUT_STRIP_TRAILING_WHITESPACE)
    message(STATUS "sdl2-config libs: ${PS2_SDL2_LIBS}")
    message(STATUS "sdl2-config cflags: ${PS2_SDL2_CFLAGS}")
else()
    set(PS2_SDL2_LIBS "-lSDL2")
    set(PS2_SDL2_CFLAGS "")
    message(STATUS "sdl2-config nao encontrado, usando -lSDL2")
endif()

separate_arguments(PS2_SDL2_LIBS_LIST UNIX_COMMAND "${PS2_SDL2_LIBS}")
separate_arguments(PS2_SDL2_CFLAGS_LIST UNIX_COMMAND "${PS2_SDL2_CFLAGS}")

# Marca o build como PS2 (por enquanto o codigo trata como Linux + SDL2)
target_compile_definitions(RetroEngine PRIVATE RETRO_PS2_BUILD=1)

# -fpermissive: Uint32 do SDL no PS2 e "long unsigned", o RSDK usa "unsigned int"
target_compile_options(RetroEngine PRIVATE -fpermissive ${PS2_SDL2_CFLAGS_LIST})

target_link_libraries(RetroEngine PRIVATE
    ${PS2_SDL2_LIBS_LIST}
    vorbisfile vorbis ogg z m
)

set_target_properties(RetroEngine PROPERTIES SUFFIX ".elf")
