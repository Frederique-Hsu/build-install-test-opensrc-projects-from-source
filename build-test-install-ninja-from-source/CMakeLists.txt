cmake_minimum_required(VERSION 4.0)

project(build_test_install_ninja_from_source)


if (CMAKE_SYSTEM_NAME STREQUAL "Windows")
    set(THIRD_PARTY_LIBS_DIR		"D:\\opensrc_repos")
elseif(CMAKE_SYSTEM_NAME STREQUAL "Linux")
    set(THIRD_PARTY_LIBS_DIR	$ENV{HOME}/opensrc_repos)
elseif(CMAKE_SYSTEM_NAME STREQUAL "Darwin")
    set(THIRD_PARTY_LIBS_DIR    /Volumes/ORICO/opensrc_repos)
endif()


set(NINJA_SOURCE_DIR        ${THIRD_PARTY_LIBS_DIR}/Ninja/ninja-src)
set(NINJA_BUILD_DIR         ${THIRD_PARTY_LIBS_DIR}/Ninja/ninja-build)
set(NINJA_PREFIX_DIR        ${THIRD_PARTY_LIBS_DIR}/Ninja/ninja-prefix)
set(NINJA_INSTALL_DIR       ${THIRD_PARTY_LIBS_DIR}/Ninja/ninja-install)

set(NINJA_GIT_REPO_NAME     Ninja)
set(NINJA_GIT_REPO_URL      https://github.com/ninja-build/ninja.git)
set(NINJA_GIT_TAG           v1.13.2)


include(ExternalProject)
ExternalProject_Add(ninja
    GIT_REPOSITORY          ${NINJA_GIT_REPO_URL}
    GIT_TAG                 ${NINJA_GIT_TAG}
    GIT_PROGRESS            TRUE
    SOURCE_DIR              ${NINJA_SOURCE_DIR}
    BINARY_DIR              ${NINJA_BUILD_DIR}
    PREFIX                  ${NINJA_PREFIX_DIR}
    UPDATE_DISCONNECTED     TRUE
    
    CONFIGURE_COMMAND       ${CMAKE_COMMAND} -S ${NINJA_SOURCE_DIR} -B ${NINJA_BUILD_DIR} -G "Unix Makefiles"
                            -DCMAKE_BUILD_TYPE=MinSizeRel
                            -DCMAKE_INSTALL_PREFIX=${NINJA_INSTALL_DIR}
                            -DBUILD_TESTING=ON
                            
	BUILD_COMMAND           ${CMAKE_COMMAND} --build ${NINJA_BUILD_DIR}
	BUILD_ALWAYS            FALSE
	INSTALL_COMMAND         ${CMAKE_COMMAND} --build ${NINJA_BUILD_DIR} --target install
	TEST_COMMAND            ${CMAKE_COMMAND} --build ${NINJA_BUILD_DIR} --target test
)
