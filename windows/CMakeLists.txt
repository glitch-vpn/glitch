# Project-level configuration.
cmake_minimum_required(VERSION 3.14)
project(glitch LANGUAGES CXX)

# The name of the executable created for the application. Change this to change
# the on-disk name of your application.
# Also in lib/data/vpn/routing_rules_service.dart (`ownExecutableNames`).
set(BINARY_NAME "glitch")

# Explicitly opt in to modern CMake behaviors to avoid warnings with recent
# versions of CMake.
cmake_policy(VERSION 3.14...3.25)

# Define build configuration option.
get_property(IS_MULTICONFIG GLOBAL PROPERTY GENERATOR_IS_MULTI_CONFIG)
if(IS_MULTICONFIG)
  set(CMAKE_CONFIGURATION_TYPES "Debug;Profile;Release"
    CACHE STRING "" FORCE)
else()
  if(NOT CMAKE_BUILD_TYPE AND NOT CMAKE_CONFIGURATION_TYPES)
    set(CMAKE_BUILD_TYPE "Debug" CACHE
      STRING "Flutter build mode" FORCE)
    set_property(CACHE CMAKE_BUILD_TYPE PROPERTY STRINGS
      "Debug" "Profile" "Release")
  endif()
endif()
# Define settings for the Profile build mode.
set(CMAKE_EXE_LINKER_FLAGS_PROFILE "${CMAKE_EXE_LINKER_FLAGS_RELEASE}")
set(CMAKE_SHARED_LINKER_FLAGS_PROFILE "${CMAKE_SHARED_LINKER_FLAGS_RELEASE}")
set(CMAKE_C_FLAGS_PROFILE "${CMAKE_C_FLAGS_RELEASE}")
set(CMAKE_CXX_FLAGS_PROFILE "${CMAKE_CXX_FLAGS_RELEASE}")

# Use Unicode for all projects.
add_definitions(-DUNICODE -D_UNICODE)

# Compilation settings that should be applied to most targets.
#
# Be cautious about adding new options here, as plugins use this function by
# default. In most cases, you should add new options to specific targets instead
# of modifying this function.
function(APPLY_STANDARD_SETTINGS TARGET)
  target_compile_features(${TARGET} PUBLIC cxx_std_17)
  target_compile_options(${TARGET} PRIVATE /W4 /WX /wd"4100")
  target_compile_options(${TARGET} PRIVATE /EHsc)
  target_compile_definitions(${TARGET} PRIVATE "_HAS_EXCEPTIONS=0")
  target_compile_definitions(${TARGET} PRIVATE "$<$<CONFIG:Debug>:_DEBUG>")
endfunction()

# Flutter library and tool build rules.
set(FLUTTER_MANAGED_DIR "${CMAKE_CURRENT_SOURCE_DIR}/flutter")
add_subdirectory(${FLUTTER_MANAGED_DIR})

# Application build; see runner/CMakeLists.txt.
add_subdirectory("runner")


# Generated plugin build rules, which manage building the plugins and adding
# them to the application.
include(flutter/generated_plugins.cmake)


# === Installation ===
# Support files are copied into place next to the executable, so that it can
# run in place. This is done instead of making a separate bundle (as on Linux)
# so that building and running from within Visual Studio will work.
set(BUILD_BUNDLE_DIR "$<TARGET_FILE_DIR:${BINARY_NAME}>")
# Make the "install" step default, as it's required to run.
set(CMAKE_VS_INCLUDE_INSTALL_TO_DEFAULT_BUILD 1)
if(CMAKE_INSTALL_PREFIX_INITIALIZED_TO_DEFAULT)
  set(CMAKE_INSTALL_PREFIX "${BUILD_BUNDLE_DIR}" CACHE PATH "..." FORCE)
endif()

set(INSTALL_BUNDLE_DATA_DIR "${CMAKE_INSTALL_PREFIX}/data")
set(INSTALL_BUNDLE_LIB_DIR "${CMAKE_INSTALL_PREFIX}")

install(TARGETS ${BINARY_NAME} RUNTIME DESTINATION "${CMAKE_INSTALL_PREFIX}"
  COMPONENT Runtime)

install(FILES "${FLUTTER_ICU_DATA_FILE}" DESTINATION "${INSTALL_BUNDLE_DATA_DIR}"
  COMPONENT Runtime)

install(FILES "${FLUTTER_LIBRARY}" DESTINATION "${INSTALL_BUNDLE_LIB_DIR}"
  COMPONENT Runtime)

if(PLUGIN_BUNDLED_LIBRARIES)
  install(FILES "${PLUGIN_BUNDLED_LIBRARIES}"
    DESTINATION "${INSTALL_BUNDLE_LIB_DIR}"
    COMPONENT Runtime)
endif()

# Copy the native assets provided by the build.dart from all packages.
set(NATIVE_ASSETS_DIR "${PROJECT_BUILD_DIR}native_assets/windows/")
install(DIRECTORY "${NATIVE_ASSETS_DIR}"
   DESTINATION "${INSTALL_BUNDLE_LIB_DIR}"
   COMPONENT Runtime)

# Fully re-copy the assets directory on each build to avoid having stale files
# from a previous install.
set(FLUTTER_ASSET_DIR_NAME "flutter_assets")
install(CODE "
  file(REMOVE_RECURSE \"${INSTALL_BUNDLE_DATA_DIR}/${FLUTTER_ASSET_DIR_NAME}\")
  " COMPONENT Runtime)
install(DIRECTORY "${PROJECT_BUILD_DIR}/${FLUTTER_ASSET_DIR_NAME}"
  DESTINATION "${INSTALL_BUNDLE_DATA_DIR}" COMPONENT Runtime)

# Install the AOT library on non-Debug builds only.
install(FILES "${AOT_LIBRARY}" DESTINATION "${INSTALL_BUNDLE_DATA_DIR}"
  CONFIGURATIONS Profile;Release
  COMPONENT Runtime)

# The Visual C++ runtime, app-local: a clean Windows has none, and the runner
# and the plugins link it. The newest redistributable folder of the Visual
# Studio that builds the app (the one VCToolsRedistDir names, else the one
# found beside the compiler).
set(VC_RUNTIME_DLLS vcruntime140.dll vcruntime140_1.dll msvcp140.dll)
if(DEFINED ENV{VCToolsRedistDir})
  file(TO_CMAKE_PATH "$ENV{VCToolsRedistDir}" VC_REDIST_DIR_FROM_ENV)
  file(GLOB VC_REDIST_CRT_DIRS "${VC_REDIST_DIR_FROM_ENV}/x64/Microsoft.VC*.CRT")
endif()
if(NOT VC_REDIST_CRT_DIRS)
  # <VS>/VC/Tools/MSVC/<version>/bin/Hostx64/x64/cl.exe -> <VS>/VC
  get_filename_component(VC_INSTALL_DIR
    "${CMAKE_CXX_COMPILER}/../../../../../../.." ABSOLUTE)
  file(GLOB VC_REDIST_CRT_DIRS
    "${VC_INSTALL_DIR}/Redist/MSVC/*/x64/Microsoft.VC*.CRT")
  list(SORT VC_REDIST_CRT_DIRS COMPARE NATURAL ORDER DESCENDING)
endif()
set(VC_RUNTIME_DIR "")
foreach(CRT_DIR IN LISTS VC_REDIST_CRT_DIRS)
  set(CRT_COMPLETE TRUE)
  foreach(DLL IN LISTS VC_RUNTIME_DLLS)
    if(NOT EXISTS "${CRT_DIR}/${DLL}")
      set(CRT_COMPLETE FALSE)
    endif()
  endforeach()
  if(CRT_COMPLETE)
    set(VC_RUNTIME_DIR "${CRT_DIR}")
    break()
  endif()
endforeach()
if(NOT VC_RUNTIME_DIR)
  message(FATAL_ERROR
    "The Visual C++ runtime (${VC_RUNTIME_DLLS}) was not found in "
    "<Visual Studio>/VC/Redist/MSVC/<version>/x64/Microsoft.VC*.CRT, and an "
    "app without it does not start on a clean Windows. Install Visual "
    "Studio's \"Desktop development with C++\" workload, or run the build "
    "from its Developer Command Prompt so VCToolsRedistDir is set.")
endif()
message(STATUS "Visual C++ runtime from ${VC_RUNTIME_DIR}")
foreach(DLL IN LISTS VC_RUNTIME_DLLS)
  install(FILES "${VC_RUNTIME_DIR}/${DLL}"
    DESTINATION "${INSTALL_BUNDLE_LIB_DIR}" COMPONENT Runtime)
endforeach()
