# The runner's decisions, tested without Flutter and without touching Windows'
# settings. The app's build does not include this project: run.ps1 builds and runs it.
cmake_minimum_required(VERSION 3.14)
project(glitch_runner_tests LANGUAGES CXX)
enable_testing()

# A test of ../runner/<name>.cpp, with the options APPLY_STANDARD_SETTINGS in
# ../CMakeLists.txt gives the runner.
function(add_runner_test name)
  add_executable(${name}_test "${name}_test.cpp" "../runner/${name}.cpp")
  target_compile_features(${name}_test PRIVATE cxx_std_17)
  target_compile_options(${name}_test PRIVATE /W4 /WX /wd"4100" /EHsc)
  target_compile_definitions(${name}_test PRIVATE
    UNICODE _UNICODE NOMINMAX "_HAS_EXCEPTIONS=0")
  target_include_directories(${name}_test PRIVATE "../runner")
  add_test(NAME ${name} COMMAND ${name}_test)
  # A wait that nothing ends lasts for ever.
  set_tests_properties(${name} PROPERTIES TIMEOUT 60)
endfunction()

add_runner_test(account_mutex)
add_runner_test(kill_switch_block)
target_link_libraries(kill_switch_block_test PRIVATE fwpuclnt ws2_32)
add_runner_test(link_forwarding)
add_runner_test(system_proxy)
