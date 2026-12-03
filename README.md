# Built (or install, test) the opensrc projects from source

This repository is only reserved to manage and store the scripts which are used to automatically build the sources of some famous open-source projects,

manage their dependencies chain, install their building artifacts (i.e. binaries, headers and libraries), and necessary carry out unit testing, project-by-project.

## Script languages

The script I used is mainly CMake script, sometimes plus the shell script or Makefile script.


## Dependencies chain management

On contrast to some mainstream package manager, I prefer to use the native CMake ExternalProject\_Add() tool to inroduce and manage the dependent library project.

This way assigned developer more autonomy and options, from 

- how to configure the project with customized arguments,

- where to install the artifacts

- whether or not to carry out the testing

to 

- how to link against the libraries to your main project.

- quite visibly and easily select your interested version tag of dependent project's repository.

and so forth.


## More information or sections to append in the future
