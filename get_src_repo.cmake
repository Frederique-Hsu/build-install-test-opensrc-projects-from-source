cmake_minimum_required(VERSION  4.0)

find_program(Git REQUIRED)
if (NOT GITFOUND)
    message(FATAL_ERROR "Git not found!")
endif()

#===============================================================================

function(check_git_submodules_update_status 
         repo_dir)

    execute_process(
        COMMAND     ${GIT_EXECUTABLE} -C ${repo_dir} submodule status
        OUTPUT_VARIABLE     submodules_list
        RESULT_VARIABLE     git_result
        OUTPUT_STRIP_TRAILING_WHITESPACE
    )
    if (NOT git_result EQUAL 0)
        message(FATAL_ERROR "Failed to get submodules status")
    endif()

    string(REPLACE "\n" ":" lines "${submodules_list}")
    foreach(line    ${lines})
        string(REGEX MATCH "^[-+]" match "${line}")
        if (match)
            set(CHECK_SUBMODULES_RESULT FALSE PARENT_SCOPE)
            return()
        endif()
    endforeach()
    set(CHECK_SUBMODULES_RESULT TRUE PARENT_SCOPE)

endfunction()

#===============================================================================

function(check_user_specified_branch_existed 
         repo_dir
         user_specified_branch)

    execute_process(
        COMMAND     ${GIT_EXECUTABLE} -C ${repo_dir} branch
        OUTPUT_VARIABLE     branch_list
        OUTPUT_STRIP_TRAILING_WHITESPACE
    )

    string(REPLACE "\n" ":" branch_lines "${branch_list}")
    message(STATUS "Branch list on local repository:")
    foreach(branch_line     ${branch_list})
        message(STATUS "${branch_line}")
        
        if (${branch_line} MATCHES "${user_specified_branch}")
            set(USER_SPECIFIED_BRANCH_EXISTED TRUE PARENT_SCOPE)
            return()
        endif()
    endforeach()
    set(USER_SPECIFIED_BRANCH_EXISTED FALSE PARENT_SCOPE)

endfunction()

#===============================================================================

function(check_user_specified_tag_existed
         repo_dir
         user_specified_tag)

    execute_process(
        COMMAND     ${GIT_EXECUTABLE} -C ${repo_dir} tag
        OUTPUT_VARIABLE     tag_list
        OUTPUT_STRIP_TRAILING_WHITESPACE
    )

    string(REPLACE "\n" ":" tag_lines "${tag_list}")
    message(STATUS "Tag list on local repository:")
    foreach(tag_line    ${tag_list})
        message(STATUS "${tag_line}")

        if (${tag_line} STREQUAL ${user_specified_tag})
            set(USER_SPECIFIED_TAG_EXISTED TRUE PARENT_SCOPE)
            return()
        endif()
    endforeach()
    set(USER_SPECIFIED_TAG_EXISTED FALSE PARENT_SCOPE)

endfunction()

#===============================================================================

function(check_user_specified_commit_id_existed
         repo_dir
         user_specified_commit_id)

endfunction()

#===============================================================================

function(check_remote_tag_existed
         repo_dir
         remote_tag)

    execute_process(
        COMMAND     ${GIT_EXECUTABLE} -C ${repo_dir} ls-remote --tags origin
        OUTPUT_VARIABLE     remote_tag_list
        OUTPUT_STRIP_TRAILING_WHITESPACE
    )

    if (remote_tag_list MATCHES "ref/tags/${remote_tag}")
        set(REMOTE_TAG_EXISTED TRUE PARENT_SCOPE)
    else()
        set(REMOTE_TAG_EXISTED FALSE PARENT_SCOPE)
    endif()

endfunction()

#===============================================================================

function(check_remote_branch_existed
         repo_dir
         remote_branch)

    execute_process(
        COMMAND     ${GIT_EXECUTABLE} -C ${repo_dir} ls-remote --heads origin
        OUTPUT_VARIABLE     remote_branch_list
        OUTPUT_STRIP_TRAILING_WHITESPACE
    )

    if (remote_branch_list MATCHES "refs/heads/${remote_branch}")
        set(REMOTE_BRANCH_EXISTED TRUE PARENT_SCOPE)
    else()
        set(REMOTE_BRANCH_EXISTED FALSE PARENT_SCOPE)
    endif()

endfunction()

#===============================================================================

function(get_src_repo_checkout_branch
         src_dir
         git_branch
         git_depth
         git_repo_url
         git_repo_name)

    message(STATUS "")

        #=======================================================================
        if (NOT EXISTS ${src_dir}/.git)
            message(STATUS "Git shallowly clone the ${git_repo_name} repository...")
            execute_process(
                COMMAND     ${GIT_EXECUTABLE} clone --depth=${git_depth} --branch=${git_branch}
                            ${git_repo_url} ${src_dir}
                RESULT_VARIABLE     git_clone_result
            )
            if (NOT git_clone_result EQUAL 0)
                message(FATAL_ERROR "Failed to git clone the ${git_repo_name} repository!")
            endif()

            message(STATUS "and checkout ${git_branch} branch from ${git_repo_name} repository...")
            execute_process(
                COMMAND     ${GIT_EXECUTABLE} -C ${src_dir} checkout ${git_branch}
                OUTPUT_VARIABLE     git_checkout_result
            )
            execute_process(
                COMMAND     ${GIT_EXECUTABLE} -C ${src_dir} submodule status
                OUTPUT_VARIABLE     submodule_list_result
            )
            message(STATUS "${git_repo_name} repository's submodule list = ")
            message(STATUS "${submodule_list_result}")

            if (NOT submodule_list_result STREQUAL "")
                execute_process(
                    COMMAND     ${GIT_EXECUTABLE} -C ${src_dir} submodule update --init --recursive
                                --depth=${git_depth}
                    RESULT_VARIABLE     git_submodule_update_result
                )
            endif()
            message(STATUS "Git clone ${git_repo_name} repository, checkout ${git_branch} branch DONE!")

        #=======================================================================
        else()
            message(STATUS "Checkout ${git_branch} branch from ${git_repo_name} repository...")
            execute_process(
                COMMAND     ${GIT_EXECUTABLE} -C ${src_dir} rev-parse --abbrev-ref HEAD
                OUTPUT_VARIABLE     current_branch
                OUTPUT_STRIP_TRAILING_WHITESPACE
            )
            message(STATUS "current branch of ${git_repo_name} repository is: ${current_branch}")

            if (NOT ${current_branch} STREQUAL ${git_branch})
                message(STATUS "Switching ${git_repo_name} repository to ${git_branch} branch")
                check_remote_branch_existed(${src_dir} ${git_branch})

                if (REMOTE_BRANCH_EXISTED STREQUAL TRUE)
                    message(STATUS "remote branch ${git_branch} existed.")

                    execute_process(
                        COMMAND     ${GIT_EXECUTABLE} -C ${src_dir} fetch --depth=${git_depth}
                                    origin ${git_branch}:${git_branch}
                        RESULT_VARIABLE     git_fetch_result
                    )
                    
                    if (git_fetch_result EQUAL 0)
                        execute_process(
                            COMMAND     ${GIT_EXECUTABLE} -C ${src_dir} checkout ${git_branch}
                            RESULT_VARIABLE     git_checkout_branch_result
                        )
                        execute_process(
                            COMMAND     ${GIT_EXECUTABLE} -C ${src_dir} submodule update --init
                                        --recursive --depth=${git_depth}
                            RESULT_VARIABLE     git_submodule_result
                        )
                        check_git_submodules_update_status(${src_dir})
                        if (CHECK_SUBMODULES_RESULT STREUAL TRUE)
                            message(STATUS "${git_repo_name} repository had succeeded in updating submodules.")
                        else()
                            message(FATAL_ERROR "${git_repo_name} repository failed to update submodules.")
                        endif()
                    endif()

                elseif(REMOTE_BRANCH_EXISTED STREQUAL FALSE)
                    message(FATAL_ERROR "${git_repo_name} repository has no remote branch ${git_branch}")
                endif()
                message(STATUS "Switching ${git_branch} repository to ${git_branch} branch DONE!")
                
            else()  
                message(STATUS "Git pull ${git_branch} branch of ${git_repo_name} repository, and update submodules.")
                execute_process(
                    COMMAND     ${GIT_EXECUTABLE} -C ${src_dir} pull origin ${git_branch}
                    RESULT_VARIABLE     git_pull_result
                )
                execute_process(
                    COMMAND     ${GIT_EXECUTABLE} -C ${src_dir} submodule update --init --recursive 
                                --depth=${git_depth}
                    RESULT_VARIABLE     git_submodule_update_result
                )

                check_git_submodule_update_status(${src_dir})
                if (CHECK_SUBMODULES_RESULT STREQUAL TRUE)
                    message(STATUS "${git_repo_name} repository has succeeded in updating submodules.")
                elseif(CHECK_SUBMODULES_RESULT STREQUAL FALSE)
                    message(FATAL_ERROR "${git_repo_name} repository failed to update submodules.")
                endif()
            endif()
            message(STATUS "Checkout ${git_branch} branch from ${git_repo_name} repository DONE!")
        endif()

    message(STATUS "")

endfunction()

#===============================================================================

function(get_src_repo_checkout_tag
         src_dir
         git_tag
         git_depth
         git_repo_url
         git_repo_name)

    message(STATUS "")
    #===========================================================================
    if (NOT EXISTS ${src_dir}/.git)
        message(STATUS "Git shallowly clone the ${git_repo_name} repository...")

        execute_process(
            COMMAND     ${GIT_EXECUTABLE} clone --depth=${git_depth} ${git_repo_url} ${src_dir}
            RESULT_VARIABLE     git_clone_result
        )
        if (NOT git_clone_result EQUAL 0)
            message(FATAL_ERROR "Failed to git clone the ${git_repo_name} repository")
        endif()

        execute_process(
            COMMAND     ${GIT_EXECUTABLE} -C ${src_dir} fetch --no-tags origin tag ${git_tag}
            RESULT_VARIABLE     git_fetch_tag_result
            OUTPUT_STRIP_TRAILING_WHITESPACE
        )
        execute_process(
            COMMAND     ${GIT_EXECUTABLE} -C ${src_dir} switch -c ${git_tag} ${git_tag}
            RESULT_VARIABLE     git_switch_result
            OUTPUT_STRIP_TRAILING_WHITESPACE
        )
        if (NOT git_switch_result EQUAL 0)
            message(FATAL_ERROR "Failed to switch to ${git_tag} branch")
        else()
            message(STATUS "Passed to switch to ${git_tag} branch")
        endif()

        execute_process(
            COMMAND     ${GIT_EXECUTABLE} -C ${src_dir} checkout ${git_tag}
            RESULT_VARIABLE     git_checkout_tag_result
            OUTPUT_STRIP_TRAILING_WHITESPACE
        )
        execute_process(
            COMMAND     ${GIT_EXECUTABLE} -C ${src_dir} submodule status
            OUTPUT_VARIABLE     git_submodule_list
        )
        if (NOT ${git_submodule_list} STREQUAL "")
            message(STATUS "git_submodule_list = ")
            message(STATUS "${git_submodule_list}")

            execute_process(
                COMMAND     ${GIT_EXECUTABLE} -C ${src_dir} submodule update --init --recursive 
                            --depth=${git_depth}
                RESULT_VARIABLE     git_submodule_result
            )
            if (NOT git_submodule_result EQUAL 0)
                message(FATAL_ERROR "Failed to retrieve submodules of ${git_repo_name} repository.")
            endif()
            message(STATUS "Passed to retrieve submodules of ${git_repo_name} repository.")
        endif()
        message(STATUS "Git clone ${git_repo_name} repository, checkout ${git_tag} tag, update submodules DONE!")

    #===========================================================================
    else()
        message(STATUS "Checkout ${git_tag} tag from ${git_repo_name} repository...")
        check_user_specified_tag_existed(${src_dir} ${git_tag})

        if (USER_SPECIFIED_TAG_EXISTED STREQUAL TRUE)
            message(STATUS "Local tag ${git_tag} already existed")

            check_user_specified_branch_existed(${src_dir} ${git_tag})
            if (USER_SPECIFIED_BRANCH_EXISTED STREQUAL TRUE)
                message(STATUS "Local branch ${git_tag} already existed")
                
                execute_process(
                    COMMAND     ${GIT_EXECUTABLE} -C ${src_dir} checkout ${git_tag}
                    RESULT_VARIABLE     git_checkout_tag_to_branch_result
                )
                if (NOT git_checkout_tag_to_branch_result EQUAL 0)
                    message(FATAL_ERROR "Failed to checkout to ${git_tag} tag branch")
                else()
                    message(STATUS "Passed to checkout to ${git_tag} tag branch")
                endif()
            elseif(USER_SPECIFIED_BRANCH_EXISTED STREQUAL FALSE)
                message(STATUS "Local branch ${git_tag} does not yet exist")

                execute_process(
                    COMMAND     ${GIT_EXECUTABLE} -C ${src_dir} switch -c ${git_tag} ${git_tag}
                    RESULT_VARIABLE     git_switch_tag_to_branch_result
                )
                if (NOT git_switch_tag_to_branch_result EQUAL 0)
                    message(FATAL_ERROR "Failed to checkout the ${git_tag} tag branch")
                else()
                    message(STATUS "Passed to checkout the ${git_tag} tag branch")
                endif()  
            endif()

            execute_process(
                COMMAND     ${GIT_EXECUTABLE} -C ${src_dir} submodule update --init 
                            --recursive --depth=${git_depth}
                RESULT_VARIABLE     git_submodule_update_status_result
            )
            if (git_submodule_update_status_result EQUAL 0)
                message(STATUS "Update ${git_repo_name} repository's submodules PASSED!")
            else()
                message(FATAL_ERROR "Update ${git_repo_name} repository's submodules FAILED!")
            endif()

        elseif(USER_SPECIFIED_TAG_EXISTED STREQUAL FALSE)
            message(STATUS "Local tag ${git_tag} does not yet existed")

            check_remote_tag_existed(${src_dir} ${git_tag})
            if (REMOTE_TAG_EXISTED STREQUAL TRUE)
                message(STATUS "remote tag ${git_tag} existed")
                
                execute_process(
                    COMMAND     ${GIT_EXECUTABLE} -C ${src_dir} fetch --depth=${git_depth} 
                                --no-tags origin tag ${git_tag}
                    RESULT_VARIABLE     git_fetch_tag_result
                )
                if (NOT git_fetch_tag_result EQUAL 0)
                    message(FATAL_ERROR "Fetch remote tag ${git_tag} FAILED")
                else()
                    message(STATUS "Fetch remote tag ${git_tag} PASSED!")
                endif()

                execute_process(
                    COMMAND     ${GIT_EXECUTABLE} -C ${src_dir} switch -c ${git_tag} ${git_tag}
                    RESULT_VARIABLE     git_switch_tag_to_branch_result
                )
                if (git_switch_tag_to_branch_result EQUAL 0)
                    message(STATUS "Switch to ${git_tag} branch PASSED!")
                else()
                    message(FATAL_ERROR "Switch to ${git_tag} branch FAILED!")
                endif()

                execute_process(
                    COMMAND     ${GIT_EXECUTABLE} -C ${src_dir} submodule update --init 
                                --recursive --depth=${git_depth}
                    RESULT_VARIABLE     git_submodule_update_status_result
                )
                if (git_submodule_update_status_result EQUAL 0)
                    message(STATUS "Update ${git_repo_name} repository's submodules PASSED!")
                else()
                    message(FATAL_ERROR "Update ${git_repo_name} repository's submodules FAILED!")
                endif()

            elseif(REMOTE_TAG_EXISTED STREQUAL FALSE)
                message(FATAL_ERROR "Remote tag ${git_tag} does not yet existed, change a valid tag and try again.")
            endif()
        endif()
        message(STATUS "Checkout ${git_tag} tag DONE!")
    endif()
    message(STATUS "")

endfunction()

#===============================================================================

function(get_src_repo_checkout_commit_id
         src_dir
         git_commit_id
         git_depth
         git_repo_url
         git_repo_name)

endfunction()
