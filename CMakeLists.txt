
cmake_minimum_required(VERSION 3.20)

project(BrickSmash LANGUAGES C ASM_NASM)

# O código usa recursos do GCC (sysv_abi, -static-libgcc, -no-pie)
if(MSVC)
    message(FATAL_ERROR
            "Brick Smash precisa de GCC: use MinGW-w64 no Windows "
            "(o toolchain que vem com o CLion serve), não o MSVC.")
endif()

# ============================================================
# Dependências em external/ (ignorada pelo git)
# Quem clona o repositório não tem essa pasta: cada dependência que
# faltar é baixada aqui, no commit exato com que o jogo foi testado.
# Uma pasta que já existe nunca é baixada de novo nem alterada.
# ============================================================
include(FetchContent)

set(BS_EXTERNAL "${CMAKE_SOURCE_DIR}/external")

function(bs_baixar_dependencia nome pasta url)
    if(EXISTS "${pasta}/CMakeLists.txt")
        return()
    endif()
    message(STATUS "Baixando ${nome} em ${pasta}")
    FetchContent_Declare(${nome}
            URL "${url}"
            DOWNLOAD_EXTRACT_TIMESTAMP TRUE
            SOURCE_DIR "${pasta}"
            # só baixa; o add_subdirectory é feito mais abaixo
            SOURCE_SUBDIR "nao-adicionar"
    )
    FetchContent_MakeAvailable(${nome})
endfunction()

set(BS_GITHUB "https://github.com")

if(WIN32)
    bs_baixar_dependencia(bs_sdl "${BS_EXTERNAL}/SDL"
            "${BS_GITHUB}/libsdl-org/SDL/archive/ce3af25d40d8d718cb5f04eea417ef111b693413.tar.gz")
else()
    # No Linux usa o SDL3 instalado; se não houver, compila o de external/
    find_package(SDL3 CONFIG QUIET)
    if(NOT SDL3_FOUND)
        bs_baixar_dependencia(bs_sdl "${BS_EXTERNAL}/SDL"
                "${BS_GITHUB}/libsdl-org/SDL/archive/ce3af25d40d8d718cb5f04eea417ef111b693413.tar.gz")
    endif()
endif()

bs_baixar_dependencia(bs_sdl_mixer "${BS_EXTERNAL}/SDL_mixer"
        "${BS_GITHUB}/libsdl-org/SDL_mixer/archive/ccb4670fe5bd6da3c9acb9132f77062fdd39425d.tar.gz")

bs_baixar_dependencia(bs_sdl_ttf "${BS_EXTERNAL}/SDL_ttf"
        "${BS_GITHUB}/libsdl-org/SDL_ttf/archive/449c2c7dc7a092bc8d7d4ddd8ffa4190b9a65325.tar.gz")

# Submódulos do SDL_ttf (bibliotecas embutidas), nos commits que ele fixa
bs_baixar_dependencia(bs_freetype "${BS_EXTERNAL}/SDL_ttf/external/freetype"
        "${BS_GITHUB}/libsdl-org/freetype/archive/e68b75d34dc591a3f8e86962af329e5f1588a7d5.tar.gz")
bs_baixar_dependencia(bs_harfbuzz "${BS_EXTERNAL}/SDL_ttf/external/harfbuzz"
        "${BS_GITHUB}/libsdl-org/harfbuzz/archive/950d232cdcd29e2e83a2099307e5624a8f1aa937.tar.gz")
bs_baixar_dependencia(bs_plutosvg "${BS_EXTERNAL}/SDL_ttf/external/plutosvg"
        "${BS_GITHUB}/libsdl-org/plutosvg/archive/96e115bc0f837dbccf260a05ad23978b6b54f731.tar.gz")
bs_baixar_dependencia(bs_plutovg "${BS_EXTERNAL}/SDL_ttf/external/plutovg"
        "${BS_GITHUB}/libsdl-org/plutovg/archive/a6e0d682d08a5e993694ad82a23e5d45e831f315.tar.gz")

bs_baixar_dependencia(bs_sdl3_gfx "${BS_EXTERNAL}/SDL3_gfx"
        "${BS_GITHUB}/sabdul-khabir/SDL3_gfx/archive/0bbee988bb0caa3e98a9d78c7a2d106925c8275a.tar.gz")

# freetype/harfbuzz embutidos (estáticos) no SDL3_ttf, sem depender
# de vcpkg, GStreamer ou de pacotes instalados na máquina
set(SDLTTF_VENDORED ON CACHE BOOL "" FORCE)

# ============================================================
# Configuração da plataforma
# ============================================================
if(WIN32)
    set(CMAKE_ASM_NASM_OBJECT_FORMAT win64)

    # windres é localizado automaticamente ao lado do gcc do toolchain
    enable_language(RC)

    add_subdirectory(external/SDL EXCLUDE_FROM_ALL)
    add_subdirectory(external/SDL_mixer EXCLUDE_FROM_ALL)
    add_subdirectory(external/SDL_ttf EXCLUDE_FROM_ALL)

    # ========================================================
    # Wrappers System V
    # ========================================================
    add_library(sysv_wrappers STATIC
            wrapper/wrapper_sysv.c
    )

    target_link_libraries(sysv_wrappers PRIVATE
            SDL3_mixer::SDL3_mixer
    )

    target_include_directories(sysv_wrappers PRIVATE
            "${CMAKE_SOURCE_DIR}/external/SDL/include"
            "${CMAKE_SOURCE_DIR}/external/SDL3_gfx"
            "${CMAKE_SOURCE_DIR}/external/SDL_mixer/include"
            "${CMAKE_SOURCE_DIR}/external/SDL_ttf/include"
    )

else()
    set(CMAKE_ASM_NASM_OBJECT_FORMAT elf64)

    if(NOT SDL3_FOUND)
        add_subdirectory(external/SDL EXCLUDE_FROM_ALL)
    endif()

    add_subdirectory(external/SDL_mixer EXCLUDE_FROM_ALL)
    add_subdirectory(external/SDL_ttf EXCLUDE_FROM_ALL)
endif()

# ============================================================
# SDL3_gfx compilado aqui mesmo, como biblioteca estática:
# sem DLL separada, sem runtime do Visual C++ e sem exigir
# SDL3_gfx instalado no Linux
# ============================================================
add_library(SDL3_gfx_static STATIC
        external/SDL3_gfx/SDL3_framerate.c
        external/SDL3_gfx/SDL3_gfxPrimitives.c
        external/SDL3_gfx/SDL3_imageFilter.c
        external/SDL3_gfx/SDL3_rotozoom.c
)

target_include_directories(SDL3_gfx_static PUBLIC
        "${CMAKE_SOURCE_DIR}/external/SDL3_gfx"
)

target_link_libraries(SDL3_gfx_static PRIVATE
        SDL3::SDL3
        $<$<BOOL:${UNIX}>:m>
)

# ============================================================
# Executável
# ============================================================
add_executable(BrickSmash
        src/main.asm
        src/util.asm
        src/audio.asm
        src/window.asm
        src/main_menu.asm
        src/brick.asm
        src/HUD.asm
        src/input.asm
        src/paddle.asm
        src/powerup.asm
        src/score.asm
        src/ball.asm
        src/ball_animation.asm
        src/collision.asm
        src/materials.asm
        src/pause.asm
        src/render.asm
        src/game.asm
        src/game_result.asm
        src/state_machine.asm
)

# Símbolos de debug do NASM: só no Debug, via CMAKE_ASM_NASM_FLAGS_DEBUG
target_compile_options(BrickSmash PRIVATE
        $<$<COMPILE_LANGUAGE:ASM_NASM>:-I${CMAKE_SOURCE_DIR}/includes/>
        $<$<AND:$<COMPILE_LANGUAGE:ASM_NASM>,$<BOOL:${WIN32}>>:-DWIN32>
)

# ============================================================
# Configuração de Debug e Linker
# ============================================================
if(WIN32)
    set(CMAKE_ASM_NASM_FLAGS_DEBUG "-g -F cv8")

elseif(UNIX AND NOT APPLE)
    set(CMAKE_ASM_NASM_FLAGS_DEBUG "-g -F dwarf")

    target_link_options(BrickSmash PRIVATE
            -no-pie
            -Wl,--no-warn-execstack
    )
endif()

# ============================================================
# Linkagem
# ============================================================
if(WIN32)

    target_include_directories(BrickSmash PRIVATE
            "${CMAKE_SOURCE_DIR}/external/SDL/include"
            "${CMAKE_SOURCE_DIR}/external/SDL3_gfx"
            "${CMAKE_SOURCE_DIR}/external/SDL_mixer/include"
            "${CMAKE_SOURCE_DIR}/external/SDL_ttf/include"
    )

    # Ordem importante: wrappers depois das libs do SDL
    target_link_libraries(BrickSmash PRIVATE
            sysv_wrappers
            SDL3::SDL3
            SDL3_ttf::SDL3_ttf
            SDL3_mixer::SDL3_mixer
            SDL3_gfx_static
    )

    # libgcc embutida: o exe não pede libgcc_s_seh-1.dll
    target_link_options(BrickSmash PRIVATE -static-libgcc)

    # Pasta bin do MinGW (a mesma do gcc em uso)
    get_filename_component(MINGW_BIN_DIR "${CMAKE_C_COMPILER}" DIRECTORY)

    add_custom_command(TARGET BrickSmash POST_BUILD
            COMMAND ${CMAKE_COMMAND} -E copy_if_different
            "$<TARGET_FILE:SDL3::SDL3>"
            "$<TARGET_FILE_DIR:BrickSmash>"

            COMMAND ${CMAKE_COMMAND} -E copy_if_different
            "$<TARGET_FILE:SDL3_mixer::SDL3_mixer>"
            "$<TARGET_FILE_DIR:BrickSmash>"

            COMMAND ${CMAKE_COMMAND} -E copy_if_different
            "$<TARGET_FILE:SDL3_ttf::SDL3_ttf>"
            "$<TARGET_FILE_DIR:BrickSmash>"

            VERBATIM
    )

    # O SDL3_ttf (harfbuzz embutido) usa as threads do MinGW; a DLL só
    # existe em toolchains com threads POSIX, como o MinGW do CLion
    if(EXISTS "${MINGW_BIN_DIR}/libwinpthread-1.dll")
        add_custom_command(TARGET BrickSmash POST_BUILD
                COMMAND ${CMAKE_COMMAND} -E copy_if_different
                "${MINGW_BIN_DIR}/libwinpthread-1.dll"
                "$<TARGET_FILE_DIR:BrickSmash>"
                VERBATIM
        )
    endif()

else()

    # SDL3, SDL3_mixer, SDL3_ttf e SDL3_gfx_static já propagam seus
    # includes pelos targets; os headers do SDL em external/ não são
    # usados para não misturar versões com o SDL3 do sistema
    target_link_libraries(BrickSmash PRIVATE
            SDL3::SDL3
            SDL3_ttf::SDL3_ttf
            SDL3_gfx_static
            SDL3_mixer::SDL3_mixer
    )

endif()

# ============================================================
# Propriedades do executável
# ============================================================
set_target_properties(BrickSmash PROPERTIES
        LINKER_LANGUAGE C
)
