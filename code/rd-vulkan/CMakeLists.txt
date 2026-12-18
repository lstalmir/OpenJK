#============================================================================
# Copyright (C) 2013 - 2018, OpenJK contributors
#
# This file is part of the OpenJK source code.
#
# OpenJK is free software; you can redistribute it and/or modify it
# under the terms of the GNU General Public License version 2 as
# published by the Free Software Foundation.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with this program; if not, see <http://www.gnu.org/licenses/>.
#============================================================================

# Make sure the user is not executing this script directly
if(NOT InOpenJK)
	message(FATAL_ERROR "Use the top-level cmake script!")
endif(NOT InOpenJK)

if(BuildSPRdVulkan OR BuildJK2SPRdVulkan)

	set(SPRDVulkanRendererIncludeDirectories ${SPDir})
	set(SPRDVulkanRendererIncludeDirectories
		${SharedDir}
		${SPRDVulkanRendererIncludeDirectories}
		"${SPDir}/rd-vulkan"
		"${GSLIncludeDirectory}"
		)

	# Modular Renderer crap (let's hope this works..)

	# Defines
	set(SPRDVulkanDefines ${SharedDefines} "RENDERER" "_JK2EXE")

	# Files

	# GHOUL 2
	set(SPRDVulkanG2Files
		"${SPDir}/ghoul2/G2.h"
		"${SPDir}/ghoul2/ghoul2_gore.h"
		"${SPDir}/rd-vulkan/G2_API.cpp"
		"${SPDir}/rd-vulkan/G2_bolts.cpp"
		"${SPDir}/rd-vulkan/G2_bones.cpp"
		"${SPDir}/rd-vulkan/G2_misc.cpp"
		"${SPDir}/rd-vulkan/G2_surfaces.cpp"
		)
	source_group("ghoul2" FILES ${SPRDVulkanG2Files})
	set(SPRDVulkanFiles ${SPRDVulkanFiles} ${SPRDVulkanG2Files})

	# Transparently use either bundled or system jpeg.
	list(APPEND SPRDVulkanRendererIncludeDirectories ${JPEG_INCLUDE_DIR})
	list(APPEND SPRDVulkanRendererLibraries          ${JPEG_LIBRARIES})

	# Transparently use either bundled or system libpng.  Order is important --
	# libpng used zlib, so it must come before it on the linker command line.
	list(APPEND SPRDVulkanRendererIncludeDirectories ${PNG_INCLUDE_DIRS})
	list(APPEND SPRDVulkanRendererLibraries          ${PNG_LIBRARIES})

	# Transparently use either bundled or system zlib.
	list(APPEND SPRDVulkanRendererIncludeDirectories ${ZLIB_INCLUDE_DIR})
	list(APPEND SPRDVulkanRendererLibraries          ${ZLIB_LIBRARIES})

	# Transparently use our bundled minizip.
	list(APPEND SPRDVulkanRendererIncludeDirectories ${MINIZIP_INCLUDE_DIRS})
	list(APPEND SPRDVulkanRendererLibraries          ${MINIZIP_LIBRARIES})

	# Transparantly make use of all renderer directories
	list(APPEND SPRDVulkanRendererIncludeDirectories "${SPDir}/rd-common")
	list(APPEND SPRDVulkanRendererIncludeDirectories "${SPDir}/rd-vulkan")

	# Misc files
	set(SPRDVulkanCommonFiles
		"${SPDir}/qcommon/matcomp.cpp"
		"${SPDir}/qcommon/q_shared.cpp"
		"${SPDir}/qcommon/q_shared.h"
		"${SPDir}/qcommon/ojk_i_saved_game.h"
		"${SPDir}/qcommon/ojk_saved_game_class_archivers.h"
		"${SPDir}/qcommon/ojk_saved_game_helper.h"
		"${SPDir}/qcommon/ojk_saved_game_helper_fwd.h"
		"${SPDir}/qcommon/ojk_scope_guard.h"
		${SharedCommonFiles}
		)
	source_group("common" FILES ${SPRDVulkanCommonFiles})
	set(SPRDVulkanFiles ${SPRDVulkanFiles} ${SPRDVulkanCommonFiles})

	# Misc files
	set(SPRDVulkanCommonSafeFiles
		${SharedCommonSafeFiles}
		)
	source_group("common/safe" FILES ${SPRDVulkanCommonSafeFiles})
	set(SPRDVulkanFiles ${SPRDVulkanFiles} ${SPRDVulkanCommonSafeFiles})

	# shader files
	set(SPRDVulkanShaderFiles
		"${SPDir}/rd-vulkan/shaders/tr_common.hlsl"
		"${SPDir}/rd-vulkan/shaders/tr_blur.hlsl"
		"${SPDir}/rd-vulkan/shaders/tr_blur_combine.hlsl"
		"${SPDir}/rd-vulkan/shaders/tr_dissolve.hlsl"
		"${SPDir}/rd-vulkan/shaders/tr_noise.hlsl"
		"${SPDir}/rd-vulkan/shaders/tr_shade.hlsl"
		"${SPDir}/rd-vulkan/shaders/tr_shade_calc.hlsl"
        "${SPDir}/rd-vulkan/shaders/tr_shade_ghoul2.hlsl"
		"${SPDir}/rd-vulkan/shaders/tr_shade_md3.hlsl"
		"${SPDir}/rd-vulkan/shaders/tr_shadows.hlsl"
		"${SPDir}/rd-vulkan/shaders/tr_skybox.hlsl"
		"${SPDir}/rd-vulkan/shaders/tr_skybox_fog.hlsl"
		"${SPDir}/rd-vulkan/shaders/tr_sun.hlsl"
		"${SPDir}/rd-vulkan/shaders/tr_wireframe.hlsl"
		)
	source_group("shaders" FILES ${SPRDVulkanShaderFiles})
	set_source_files_properties(${SPRDVulkanShaderFiles} PROPERTIES HEADER_FILE_ONLY TRUE)
	set(SPRDVulkanFiles ${SPRDVulkanFiles} ${SPRDVulkanShaderFiles})

	set(SPRDVulkanShadersOutputDirectory "${CMAKE_BINARY_DIR}/code/rd-vulkan/shaders")
	set(SPRDVulkanRendererIncludeDirectories ${SPRDVulkanRendererIncludeDirectories} ${SPRDVulkanShadersOutputDirectory})

	file(MAKE_DIRECTORY ${SPRDVulkanShadersOutputDirectory})

	# main files
	set(SPRDVulkanMainFiles
		"${SPDir}/rd-vulkan/qvk.h"
		"${SPDir}/rd-vulkan/tr_backend.cpp"
		"${SPDir}/rd-vulkan/tr_bsp.cpp"
		"${SPDir}/rd-vulkan/tr_buffer.cpp"
		"${SPDir}/rd-vulkan/tr_builders.cpp"
		"${SPDir}/rd-vulkan/tr_cmds.cpp"
		"${SPDir}/rd-vulkan/tr_curve.cpp"
		"${SPDir}/rd-vulkan/tr_draw.cpp"
		"${SPDir}/rd-vulkan/tr_ghoul2.cpp"
		"${SPDir}/rd-vulkan/tr_image.cpp"
		"${SPDir}/rd-vulkan/tr_init.cpp"
		"${SPDir}/rd-vulkan/tr_light.cpp"
		"${SPDir}/rd-vulkan/tr_local.h"
		"${SPDir}/rd-vulkan/tr_main.cpp"
		"${SPDir}/rd-vulkan/tr_marks.cpp"
		"${SPDir}/rd-vulkan/tr_mesh.cpp"
		"${SPDir}/rd-vulkan/tr_model.cpp"
		"${SPDir}/rd-vulkan/tr_quicksprite.cpp"
		"${SPDir}/rd-vulkan/tr_quicksprite.h"
		"${SPDir}/rd-vulkan/tr_scene.cpp"
		"${SPDir}/rd-vulkan/tr_shade.cpp"
		"${SPDir}/rd-vulkan/tr_shader.h"
		"${SPDir}/rd-vulkan/tr_shader.cpp"
		"${SPDir}/rd-vulkan/tr_shadows.cpp"
		"${SPDir}/rd-vulkan/tr_skin.cpp"
		"${SPDir}/rd-vulkan/tr_sky.cpp"
		"${SPDir}/rd-vulkan/tr_spv.cpp"
		"${SPDir}/rd-vulkan/tr_stl.cpp"
		"${SPDir}/rd-vulkan/tr_stl.h"
		"${SPDir}/rd-vulkan/tr_subs.cpp"
		"${SPDir}/rd-vulkan/tr_surface.cpp"
		"${SPDir}/rd-vulkan/tr_surfacesprites.cpp"
		"${SPDir}/rd-vulkan/tr_world.cpp"
		"${SPDir}/rd-vulkan/tr_WorldEffects.cpp"
		"${SPDir}/rd-vulkan/tr_WorldEffects.h"
		)
	source_group("renderer" FILES ${SPRDVulkanMainFiles})
	set(SPRDVulkanFiles ${SPRDVulkanFiles} ${SPRDVulkanMainFiles})

	set(SPRDVulkanRdCommonFiles
		"${SPDir}/rd-common/mdx_format.h"
		"${SPDir}/rd-common/tr_common.h"
		"${SPDir}/rd-common/tr_font.cpp"
		"${SPDir}/rd-common/tr_font.h"
		"${SPDir}/rd-common/tr_image_load.cpp"
		"${SPDir}/rd-common/tr_image_jpg.cpp"
		"${SPDir}/rd-common/tr_image_tga.cpp"
		"${SPDir}/rd-common/tr_image_png.cpp"
		"${SPDir}/rd-common/tr_noise.cpp"
		"${SPDir}/rd-common/tr_public.h"
		"${SPDir}/rd-common/tr_types.h")
	source_group("rd-common" FILES ${SPRDVulkanRdCommonFiles})
	set(SPRDVulkanFiles ${SPRDVulkanFiles} ${SPRDVulkanRdCommonFiles})

	find_package(Vulkan REQUIRED)
	list(APPEND SPRDVulkanRendererIncludeDirectories ${Vulkan_INCLUDE_DIR})
	list(APPEND SPRDVulkanRendererLibraries          ${Vulkan_LIBRARIES})

	# TODO: prefer dxc, which has better support for HLSL
	find_program(GLSLANG_VALIDATOR NAMES glslangValidator REQUIRED)
	include(DXC)

	set(SPRDVulkanRendererIncludeDirectories ${SPRDVulkanRendererIncludeDirectories} ${OpenJKLibDir})
    
	function(add_sp_renderer_project ProjectName Label EngineName InstallDir Component)
		add_library(${ProjectName} SHARED ${SPRDVulkanFiles})
		if(NOT MSVC)
			# remove "lib" prefix for .so/.dylib files
			set_target_properties(${ProjectName} PROPERTIES PREFIX "")
		endif()

		if(WIN32)
			install(TARGETS ${ProjectName}
				RUNTIME
				DESTINATION ${InstallDir}
				COMPONENT ${Component})
		else(WIN32)
			if(MakeApplicationBundles AND (BuildSPEngine OR BuildJK2SPEngine))
				install(TARGETS ${ProjectName}
					LIBRARY
					DESTINATION "${InstallDir}/${EngineName}.app/Contents/MacOS/"
					COMPONENT ${Component})
			else()
				install(TARGETS ${ProjectName}
					LIBRARY
					DESTINATION ${InstallDir}
					COMPONENT ${Component})
			endif()
		endif()

		install(FILES ${SPRdVulkanExtraInstallFiles}
			DESTINATION ${InstallDir}
			COMPONENT ${Component})

		set_target_properties(${ProjectName} PROPERTIES COMPILE_DEFINITIONS "${SPRDVulkanDefines}")

		# Hide symbols not explicitly marked public.
		set_property(TARGET ${ProjectName} APPEND PROPERTY COMPILE_OPTIONS ${OPENJK_VISIBILITY_FLAGS})

		set_target_properties(${ProjectName} PROPERTIES INCLUDE_DIRECTORIES "${SPRDVulkanRendererIncludeDirectories}")
		set_target_properties(${ProjectName} PROPERTIES PROJECT_LABEL ${Label})

		target_link_libraries(${ProjectName} ${SPRDVulkanRendererLibraries})

		target_compile_features(${ProjectName} PRIVATE cxx_std_17)

		# Compile shaders as a pre-build step
		set(DXC_OUTPUT_DIR "${SPRDVulkanShadersOutputDirectory}")
		add_dxc_command(TARGET ${ProjectName} FILE "${SPDir}/rd-vulkan/shaders/tr_blur.hlsl" SPIRV STAGE VS)
		add_dxc_command(TARGET ${ProjectName} FILE "${SPDir}/rd-vulkan/shaders/tr_blur.hlsl" SPIRV STAGE PS)
		add_dxc_command(TARGET ${ProjectName} FILE "${SPDir}/rd-vulkan/shaders/tr_blur_combine.hlsl" SPIRV STAGE VS)
		add_dxc_command(TARGET ${ProjectName} FILE "${SPDir}/rd-vulkan/shaders/tr_blur_combine.hlsl" SPIRV STAGE PS)
		add_dxc_command(TARGET ${ProjectName} FILE "${SPDir}/rd-vulkan/shaders/tr_dissolve.hlsl" SPIRV STAGE VS)
		add_dxc_command(TARGET ${ProjectName} FILE "${SPDir}/rd-vulkan/shaders/tr_dissolve.hlsl" SPIRV STAGE PS)
        add_dxc_command(TARGET ${ProjectName} FILE "${SPDir}/rd-vulkan/shaders/tr_fxaa.hlsl" SPIRV STAGE VS)
        add_dxc_command(TARGET ${ProjectName} FILE "${SPDir}/rd-vulkan/shaders/tr_fxaa.hlsl" SPIRV STAGE PS)
		add_dxc_command(TARGET ${ProjectName} FILE "${SPDir}/rd-vulkan/shaders/tr_shade.hlsl" SPIRV STAGE VS)
		add_dxc_command(TARGET ${ProjectName} FILE "${SPDir}/rd-vulkan/shaders/tr_shade.hlsl" SPIRV STAGE PS)
		add_dxc_command(TARGET ${ProjectName} FILE "${SPDir}/rd-vulkan/shaders/tr_shade_ghoul2.hlsl" SPIRV STAGE VS)
		add_dxc_command(TARGET ${ProjectName} FILE "${SPDir}/rd-vulkan/shaders/tr_shade_md3.hlsl" SPIRV STAGE VS)
		add_dxc_command(TARGET ${ProjectName} FILE "${SPDir}/rd-vulkan/shaders/tr_shadows.hlsl" SPIRV STAGE VS)
		add_dxc_command(TARGET ${ProjectName} FILE "${SPDir}/rd-vulkan/shaders/tr_shadows.hlsl" SPIRV STAGE PS)
		add_dxc_command(TARGET ${ProjectName} FILE "${SPDir}/rd-vulkan/shaders/tr_skybox.hlsl" SPIRV STAGE VS)
		add_dxc_command(TARGET ${ProjectName} FILE "${SPDir}/rd-vulkan/shaders/tr_skybox.hlsl" SPIRV STAGE PS)
		add_dxc_command(TARGET ${ProjectName} FILE "${SPDir}/rd-vulkan/shaders/tr_skybox_fog.hlsl" SPIRV STAGE PS)
		add_dxc_command(TARGET ${ProjectName} FILE "${SPDir}/rd-vulkan/shaders/tr_sun.hlsl" SPIRV STAGE VS)
		add_dxc_command(TARGET ${ProjectName} FILE "${SPDir}/rd-vulkan/shaders/tr_sun.hlsl" SPIRV STAGE PS)
		add_dxc_command(TARGET ${ProjectName} FILE "${SPDir}/rd-vulkan/shaders/tr_wireframe.hlsl" SPIRV STAGE VS)
		add_dxc_command(TARGET ${ProjectName} FILE "${SPDir}/rd-vulkan/shaders/tr_wireframe.hlsl" SPIRV STAGE PS)

	endfunction(add_sp_renderer_project)

	if(BuildSPRdVulkan)
		add_sp_renderer_project(${SPRDVulkanRenderer} "SP Vulkan Renderer" ${SPEngine} ${JKAInstallDir} ${JKASPClientComponent})
	endif(BuildSPRdVulkan)
	if(BuildJK2SPRdVulkan)
		set(SPRDVulkanDefines ${SPRDVulkanDefines} "JK2_MODE")
		add_sp_renderer_project(${JK2SPVulkanRenderer} "JK2 SP Vulkan Renderer" ${JK2SPEngine} ${JK2InstallDir} ${JK2SPClientComponent})
	endif(BuildJK2SPRdVulkan)

endif(BuildSPRdVulkan OR BuildJK2SPRdVulkan)
