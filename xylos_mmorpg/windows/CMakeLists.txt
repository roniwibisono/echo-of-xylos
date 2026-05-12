cmake_minimum_required(VERSION 3.14)
project(xylos_mmorpg LANGUAGES CXX)

# This value is used when generating builds using this project's build scripts.
# plugins and packages will fail to build correctly if it is changed.
set(FLUTTER_VERSION "0.1.0" CACHE STRING "Flutter version string" FORCE)

cmake_policy(VERSION 3.14...3.25)
set(CMAKE_INSTALL_PREFIX "${CMAKE_BINARY_DIR}/install")
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

# Build in release by default
if(NOT CMAKE_BUILD_TYPE)
  set(CMAKE_BUILD_TYPE Release CACHE STRING "Choose the type of build." FORCE)
endif()

# C++17 required by Flutter & Nakama gRPC
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# ── Flutter toolchain ─────────────────────────────────────────
include(flutter/generated_version.cmake OPTIONAL)

set(FLUTTER_MANAGED_DIR "${CMAKE_CURRENT_SOURCE_DIR}/flutter")

# Flutter library & wrapper
add_subdirectory(${FLUTTER_MANAGED_DIR})

# Application target
add_subdirectory("runner")

# ── Generated plugin registrant ───────────────────────────────
include(flutter/generated_plugins.cmake OPTIONAL)

# ── Install ──────────────────────────────────────────────────
install(CODE "
  file(REMOVE_RECURSE \"${CMAKE_INSTALL_PREFIX}\")
" COMPONENT Runtime)
