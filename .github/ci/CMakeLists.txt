# Copyright (C) 2026 Novavirt Inc. and/or its affiliates.
# SPDX-License-Identifier: GPL-3.0-only
cmake_minimum_required(VERSION 3.22)
project(BaseHVReleaseTests LANGUAGES CXX)
find_package(Qt6 6.8 REQUIRED COMPONENTS Core)
enable_testing()
add_executable(release-tests test-releases.cpp)
target_include_directories(release-tests PRIVATE ../../src/VBox/Frontends/VirtualBox/src/networking)
target_link_libraries(release-tests PRIVATE Qt6::Core)
add_test(NAME release-comparison COMMAND release-tests)
