# The runner's decisions, tested without Flutter and without touching Windows'
# settings. The app's build does not include this project: run.ps1 builds and runs it.
cmake_minimum_required(VERSION 3.14)
project(glitch_runner_tests LANGUAGES CXX)
enable_testing()

add_executable(system_proxy_test
  "system_proxy_test.cpp"
  "../runner/system_proxy.cpp"
)
# The options APPLY_STANDARD_SETTINGS in ../CMakeLists.txt gives the runner.
target_compile_features(system_proxy_test PRIVATE cxx_std_17)
target_compile_options(system_proxy_test PRIVATE /W4 /WX /wd"4100" /EHsc)
target_compile_definitions(system_proxy_test PRIVATE
  UNICODE _UNICODE NOMINMAX "_HAS_EXCEPTIONS=0")
target_include_directories(system_proxy_test PRIVATE "../runner")
add_test(NAME system_proxy COMMAND system_proxy_test)
# A look that is never made again waits for ever.
set_tests_properties(system_proxy PROPERTIES TIMEOUT 60)
