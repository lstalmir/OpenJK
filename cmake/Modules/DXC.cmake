
include(CMakeParseArguments)

unset (DXC_EXECUTABLE CACHE)

if (WIN32)
    set (DXC_EXECUTABLE "${OpenJKLibDir}/dxc/bin/dxc.exe")
    set (DXC_FOUND TRUE)

    # configures variables for hlsl shader compilation
    function (begin_dxc_target NAME)
        set (_DXC_TARGET_NAME ${NAME} PARENT_SCOPE)
        set (_DXC_COMPILED_SHADERS_${NAME} "" PARENT_SCOPE)
    endfunction (begin_dxc_target)

    # finalizes hlsl shader compilation and defines the build target
    function (end_dxc_target)
        set (OUTPUTS_LIST _DXC_COMPILED_SHADERS_${_DXC_TARGET_NAME})
        add_custom_target (${_DXC_TARGET_NAME}
            DEPENDS "${${OUTPUTS_LIST}}"
            )
    endfunction (end_dxc_target)

    # compiles an hlsl shader
    function (add_dxc_command)
        set (Options SPIRV)
        set (OneValueArgs STAGE ENTRY_POINT FILE OUTPUT)
        set (MultiValueArgs DEPENDS MACROS)
        cmake_parse_arguments (ARGS "${Options}" "${OneValueArgs}" "${MultiValueArgs}" ${ARGN})

        # get filename component of the input file
        get_filename_component (FILENAME ${ARGS_FILE} NAME_WE)
        set (PREPROCESSED_FILE "${CMAKE_CURRENT_BINARY_DIR}/${FILENAME}_${ARGS_STAGE}.preprocessed.hlsl")
        set (DEPS_FILE "${CMAKE_CURRENT_BINARY_DIR}/${FILENAME}_${ARGS_STAGE}.deps")

        set (DXC_COMMAND "${DXC_EXECUTABLE}")
        if (ARGS_SPIRV)
            list (APPEND DXC_COMMAND -spirv)
        endif (ARGS_SPIRV)
        if (ARGS_ENTRY_POINT)
            list (APPEND DXC_COMMAND -E "${ARGS_ENTRY_POINT}")
        elseif (ARGS_STAGE)
            list (APPEND DXC_COMMAND -E "${ARGS_STAGE}_Main")
        endif (ARGS_ENTRY_POINT)
        if (ARGS_STAGE)
            string (TOLOWER ${ARGS_STAGE} STAGE)
            list (APPEND DXC_COMMAND -T "${STAGE}_6_0")
        endif (ARGS_STAGE)
        if (ARGS_MACROS)
            foreach (MACRO IN LISTS ARGS_MACROS)
                list (APPEND DXC_COMMAND -D "${MACRO}")
                list (APPEND Macros "-D${MACRO}")
            endforeach (MACRO)
        endif (ARGS_MACROS)
        if (ARGS_OUTPUT)
            set (OUTPUT_FILE "${ARGS_OUTPUT}")
        else ()
            if (ARGS_DESTINATION)
                set (OUTPUT_FILE "${ARGS_DESTINATION}/${FILENAME}_${ARGS_STAGE}.h")
            else ()
                if (DXC_OUTPUT_DIR)
                    set (OUTPUT_FILE "${DXC_OUTPUT_DIR}/${FILENAME}_${ARGS_STAGE}.h")
                else ()
                    set (OUTPUT_FILE "${CMAKE_CURRENT_BINARY_DIR}/${FILENAME}_${ARGS_STAGE}.h")
                endif (DXC_OUTPUT_DIR)
            endif (ARGS_DESTINATION)
        endif (ARGS_OUTPUT)
        list (APPEND DXC_COMMAND -Fh "${OUTPUT_FILE}")
        list (APPEND DXC_COMMAND -Vn "${FILENAME}_${ARGS_STAGE}")
        list (APPEND DXC_COMMAND -fspv-target-env=vulkan1.1)
        if (${ARGS_STAGE} EQUAL "VS")
            list (APPEND DXC_COMMAND -fvk-invert-y)
        endif ()
        list (APPEND DXC_COMMAND $<$<CONFIG:Debug>:-Zi>)

        add_custom_command (
            OUTPUT "${OUTPUT_FILE}"
            COMMAND ${CMAKE_CXX_COMPILER} -nologo -P "${ARGS_FILE}" -Fi${PREPROCESSED_FILE} ${Macros}
            COMMAND ${DXC_COMMAND} ${PREPROCESSED_FILE}
            COMMAND ${DXC_COMMAND} "${ARGS_FILE}" -MF "${DEPS_FILE}"
            COMMENT ""
            DEPFILE "${DEPS_FILE}"
            DEPENDS "${ARGS_DEPENDS}"
            BYPRODUCTS "${PREPROCESSED_FILE}" "${DEPS_FILE}")

        set (OUTPUTS_LIST _DXC_COMPILED_SHADERS_${_DXC_TARGET_NAME})
        set (${OUTPUTS_LIST} "${${OUTPUTS_LIST}};${OUTPUT_FILE}" PARENT_SCOPE)

    endfunction (add_dxc_command)
endif (WIN32)
