# Copyright (C) 2026 Novavirt Inc. and/or its affiliates.
# SPDX-License-Identifier: GPL-3.0-only
cmake_minimum_required(VERSION 3.22)
project(BaseHVOpenSSLCheck LANGUAGES C)
include(ExternalProject)
find_package(Perl REQUIRED)
find_program(NMAKE nmake REQUIRED)
get_filename_component(src "${CMAKE_CURRENT_SOURCE_DIR}/../../../src/libs/openssl-3.5.10" ABSOLUTE)
set(build "${CMAKE_CURRENT_BINARY_DIR}/lib")
ExternalProject_Add(bundled
    SOURCE_DIR "${src}"
    BINARY_DIR "${build}"
    DOWNLOAD_COMMAND ""
    UPDATE_COMMAND ""
    CONFIGURE_COMMAND "${PERL_EXECUTABLE}" "<SOURCE_DIR>/Configure" VC-WIN64A -DRT_OS_WINDOWS
        no-shared no-asm no-tests no-apps no-docs no-quic
    BUILD_COMMAND "${NMAKE}" /nologo build_libs
    BUILD_BYPRODUCTS "${build}/libssl.lib" "${build}/libcrypto.lib"
    INSTALL_COMMAND ""
    LOG_BUILD ON LOG_OUTPUT_ON_FAILURE ON)
add_executable(link-test check.c)
add_dependencies(link-test bundled)
target_compile_definitions(link-test PRIVATE RT_OS_WINDOWS)
set_property(TARGET link-test PROPERTY MSVC_RUNTIME_LIBRARY MultiThreaded)
target_include_directories(link-test PRIVATE "${build}/include" "${src}/include")
target_link_libraries(link-test PRIVATE "${build}/libssl.lib" "${build}/libcrypto.lib"
                      ws2_32 crypt32 advapi32 user32 bcrypt)
enable_testing()
add_test(NAME openssl-static-link COMMAND link-test)
