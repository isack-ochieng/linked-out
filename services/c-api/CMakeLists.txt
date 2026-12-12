cmake_minimum_required(VERSION 3.21)

project(linkeout_api VERSION 0.1.0 LANGUAGES C)

set(CMAKE_C_STANDARD 17)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

find_package(PkgConfig REQUIRED)
pkg_check_modules(MICROHTTPD REQUIRED IMPORTED_TARGET libmicrohttpd)

add_executable(linkeout-api
    src/main.c
)

target_link_libraries(linkeout-api
    PRIVATE
        PkgConfig::MICROHTTPD
)

target_compile_options(linkeout-api
    PRIVATE
        -Wall
        -Wextra
        -Wpedantic
)
