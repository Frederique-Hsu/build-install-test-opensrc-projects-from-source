cmake_minimum_required(VERSION  4.0)

project(Build-LLVM-Clang-from-source)


if (CMAKE_SYSTEM_NAME STREQUAL "Darwin")
    set(THIRD_PARTY_LIBS_DIR    /Volumes/ORICO/opensrc_repos)
elseif (CMAKE_SYSTEM_NAME STREQUAL "Linux")
    set(THIRD_PARTY_LIBS_DIR    $ENV{HOME}/opensrc_repos)
elseif (CMAKE_SYSTEM_NAME STREQUAL "Windows")
    set(THIRD_PARTY_LIBS_DIR    "D:\\opensrc_repos")
endif()

set(LLVM_SOURCE_DIR     ${THIRD_PARTY_LIBS_DIR}/LLVM/LLVM-src)
set(LLVM_BUILD_DIR      ${THIRD_PARTY_LIBS_DIR}/LLVM/LLVM-build)
set(LLVM_PREFIX_DIR     ${THIRD_PARTY_LIBS_DIR}/LLVM/LLVM-prefix)
set(LLVM_INSTALL_DIR    ${THIRD_PARTY_LIBS_DIR}/LLVM/LLVM-install)


set(LLVM_GIT_REPO_NAME  LLVM)
set(LLVM_GIT_REPO_URL   https://github.com/llvm/llvm-project.git)

include(${CMAKE_CURRENT_LIST_DIR}/get_src_repo.cmake)
if (ON)
    # set(LLVM_GIT_BRANCH     main)
    # set(LLVM_GIT_BRANCH     release/22.x)
    set(LLVM_GIT_BRANCH     release/23.x)
    get_src_repo_checkout_branch(${LLVM_SOURCE_DIR}     ${LLVM_GIT_BRANCH}  100
                                 ${LLVM_GIT_REPO_URL}   ${LLVM_GIT_REPO_NAME})
else()
    # set(LLVM_GIT_TAG        llvmorg-22.1.8)
    set(LLVM_GIT_TAG        llvmorg-23.1.6)
    get_src_repo_checkout_tag(${LLVM_SOURCE_DIR}    ${LLVM_GIT_TAG}     100
                              ${LLVM_GIT_REPO_URL}  ${LLVM_GIT_REPO_NAME})
endif()

find_program(GIT_EXECUTABLE NAMES git REQUIRED)
message(STATUS "GIT_EXECUTABLE = ${GIT_EXECUTABLE}")
message(STATUS "CMAKE_BUILD_TYPE = ${CMAKE_BUILD_TYPE}")

include(ExternalProject)
ExternalProject_Add(LLVM
    SOURCE_DIR              ${LLVM_SOURCE_DIR}
    BINARY_DIR              ${LLVM_BUILD_DIR}
    PREFIX                  ${LLVM_PREFIX_DIR}
    UPDATE_DISCONNECTED     FALSE
    GIT_CONFIG              "core.worktree=${LLVM_SOURCE_DIR}"
    DOWNLOAD_COMMAND        ""
    # DOWNLOAD_COMMAND        ${GIT_EXECUTABLE} clone --depth=100 --branch=${LLVM_GIT_BRANCH} ${LLVM_GIT_REPO_URL} ${LLVM_SOURCE_DIR}

    CONFIGURE_COMMAND       ${CMAKE_COMMAND} -S ${LLVM_SOURCE_DIR}/llvm -B ${LLVM_BUILD_DIR} -G Ninja
                            -DCMAKE_BUILD_TYPE=RelWithDebInfo
                            -DCMAKE_INSTALL_PREFIX=${LLVM_INSTALL_DIR}
                            
                            -DLLVM_ENABLE_PROJECTS=all
                            -DLLVM_ENABLE_RUNTIMES=compiler-rt
                            -DLLVM_ENABLE_RUNTIMES=openmp

                            -DLLVM_ENABLE_ASSERTIONS=ON
                            -DLLVM_INSTALL_UTILS=ON
                            
                            -DBUILD_SHARED_LIBS=ON
                            -DCMAKE_CXX_STANDARD=23

                            -DLLVM_ENABLE_MODULES=OFF
                            -DLLVM_ENABLE_PIC=ON
                            -DLLVM_ENABLE_RTTI=ON
                            
                            -DLLVM_BUILD_TESTS=OFF

    # Build with 10 parallel jobs, otherwise, it will easily exhaust off the entire memory of the system and fail to build.
    BUILD_COMMAND           ${CMAKE_COMMAND} --build ${LLVM_BUILD_DIR} --parallel 10
    BUILD_ALWAYS            FALSE
    INSTALL_COMMAND         ${CMAKE_COMMAND} --build ${LLVM_BUILD_DIR} --target install
)

set(LLVM_BIN_DIR        ${LLVM_INSTALL_DIR}/bin)
set(LLVM_INCLUDE_DIR    ${LLVM_INSTALL_DIR}/include)
set(LLVM_LIB_DIR        ${LLVM_INSTALL_DIR}/lib)
set(LLVM_CMAKE_DIR      ${LLVM_LIB_DIR}/cmake/llvm)
set(CLANG_CMAKE_DIR     ${LLVM_LIB_DIR}/cmake/clang)
