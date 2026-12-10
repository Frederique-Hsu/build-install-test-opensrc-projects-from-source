cmake_minimum_required(VERSION  4.0)

project(build-install-test-opensrc-projects-from-source
    LANGUAGES   NONE)


if (OFF)
    include(ExternalProject)

    # 指定子模块的路径
    set(SUBMODULE_SOURCE_DIR    ${CMAKE_CURRENT_SOURCE_DIR}/Build-LLVM-Clang-from-source)
    # 指定子模块的构建目录（放在父项目配置时指定的build目录下）
    set(SUBMODULE_BUILD_DIR     ${CMAKE_CURRENT_BINARY_DIR}/Build-LLVM-Clang-from-source-build)

    set(SUBMODULE_PRESET "configure-release-linux" CACHE STRING "The CMake preset to use for the submodule")


    ExternalProject_Add(build-llvm-clang
        SOURCE_DIR              ${SUBMODULE_SOURCE_DIR}     # 指定源码目录（不要让它去下载，直接用子模块本地的代码）
        BINARY_DIR              ${SUBMODULE_BUILD_DIR}      # 指定构建目录（必须独立于父项目的构建目录，防止污染）

        UPDATE_COMMAND          ""
        DOWNLOAD_COMMAND        ""

        CONFIGURE_COMMAND       ${CMAKE_COMMAND} -E chdir ${SUBMODUEL_SOURCE_DIR}
                                ${CMAKE_COMMAND} --preset configure-release-linux
                                -S ${SUBMODUEL_SOURCE_DIR}
                                -B ${SUBMODULE_BUILD_DIR}

        BUILD_COMMAND           ${CMAKE_COMMAND} -E chdir ${SUBMODULE_SOURCE_DIR}
                                ${CMAKE_COMMAND} --build ${SUBMODULE_BUILD_DIR} --preset build-release-linux
        
        BUILD_ALWAYS            FALSE
        BUILD_IN_SOURCE         FALSE
        
        INSTALL_COMMAND         ${CMAKE_COMMAND} --build ${SUBMODULE_BUILD_DIR} --target install
    )
else()
    add_subdirectory(Build-LLVM-Clang-from-source)
endif()


add_subdirectory(build-test-install-ninja-from-source)
add_subdirectory(build-test-install-cmake-from-source)