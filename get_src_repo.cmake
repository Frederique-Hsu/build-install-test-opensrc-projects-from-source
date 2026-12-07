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
