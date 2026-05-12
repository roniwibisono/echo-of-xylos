cmake_minimum_required(VERSION 3.14)
project(runner LANGUAGES CXX)

# Define the application target.
cmake_policy(SET CMP0079 NEW)

set(BINARY_NAME "xylos_mmorpg")

# Application icon & metadata
set(APP_ICON_RESOURCE "${CMAKE_CURRENT_SOURCE_DIR}/resources/app_icon.ico")

flutter_get_plugin_registrant_files(GENERATED_PLUGIN_REGISTRANT_SOURCE)

add_executable(${BINARY_NAME} WIN32
  "flutter_window.cpp"
  "main.cpp"
  "utils.cpp"
  "win32_window.cpp"
  "${GENERATED_PLUGIN_REGISTRANT_SOURCE}"
  "runner.exe.manifest"
  "Runner.rc"
)

apply_standard_settings(${BINARY_NAME})

target_compile_definitions(${BINARY_NAME} PRIVATE
  "FLUTTER_VERSION=\"${FLUTTER_VERSION}\""
  "FLUTTER_VERSION_MAJOR=${FLUTTER_VERSION_MAJOR}"
  "FLUTTER_VERSION_MINOR=${FLUTTER_VERSION_MINOR}"
  "FLUTTER_VERSION_PATCH=${FLUTTER_VERSION_PATCH}"
  "FLUTTER_VERSION_BUILD=${FLUTTER_VERSION_BUILD}"
)

# Needed for windows/runner/utils.cpp
target_compile_definitions(${BINARY_NAME} PRIVATE NOMINMAX)

target_include_directories(${BINARY_NAME} PRIVATE
  "${CMAKE_SOURCE_DIR}"
)

target_link_libraries(${BINARY_NAME} PRIVATE flutter flutter_wrapper_app)
target_link_libraries(${BINARY_NAME} PRIVATE "dwmapi.lib")

add_dependencies(${BINARY_NAME} flutter_assemble)

# Copy Flutter artifacts to the build directory
get_property(flutter_library_destination GLOBAL PROPERTY FLUTTER_LIBRARY_DESTINATION)
install(TARGETS ${BINARY_NAME} RUNTIME DESTINATION "${CMAKE_INSTALL_PREFIX}"
        COMPONENT Runtime)
