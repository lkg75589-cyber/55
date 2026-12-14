cmake_minimum_required(VERSION 3.22)
project(echoes_signal_field LANGUAGES CXX)

include(FetchContent)
FetchContent_Declare(
    godot-cpp
    GIT_REPOSITORY https://github.com/godotengine/godot-cpp.git
    GIT_TAG godot-4.8-stable
)
FetchContent_MakeAvailable(godot-cpp)

add_library(echoes_signal_field SHARED
    src/register_types.cpp
    src/signal_field.cpp
)

target_compile_features(echoes_signal_field PRIVATE cxx_std_17)
target_include_directories(echoes_signal_field PRIVATE src)
target_link_libraries(echoes_signal_field PRIVATE godot-cpp)
