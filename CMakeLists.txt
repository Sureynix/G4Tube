cmake_minimum_required(VERSION 3.16)
project(G4Tube LANGUAGES C CXX OBJCXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_OBJCXX_STANDARD 20)

set(TIGER_SDK "~/MacOSX10.4u.sdk")


#set(CMAKE_CXX_FLAGS_RELEASE "-O0 -gstabs+ -DNDEBUG")
#set(CMAKE_OBJCXX_FLAGS_RELEASE "-O0 -gstabs+ -DNDEBUG")
#add_compile_options(-gstabs+ -O0 -maltivec -mabi=altivec -mcpu=7450)



set(CMAKE_CXX_FLAGS_RELEASE "-O0 -gdwarf-2 -gstrict-dwarf -DNDEBUG")
set(CMAKE_OBJCXX_FLAGS_RELEASE "-O0 -gdwarf-2 -gstrict-dwarf -DNDEBUG")
add_compile_options(-gdwarf-2 -gstrict-dwarf -O0 -maltivec -mabi=altivec -mcpu=7450)




add_link_options(
        -static-libstdc++
        -static-libgcc
        "-Wl,-syslibroot,${TIGER_SDK}"
        "-Wl,-framework,Cocoa"
)


file(GLOB_RECURSE APP_SOURCES CONFIGURE_DEPENDS
        "${CMAKE_CURRENT_SOURCE_DIR}/src/*.mm"
        "${CMAKE_CURRENT_SOURCE_DIR}/src/*.cpp"
        "${CMAKE_CURRENT_SOURCE_DIR}/src/*.c"
)

add_executable(G4Tube ${APP_SOURCES})
target_compile_options(G4Tube PRIVATE
        "-iframework" "${TIGER_SDK}/System/Library/Frameworks"
)
add_custom_command(TARGET G4Tube POST_BUILD
        COMMAND python3 "${CMAKE_SOURCE_DIR}/patch_dwarf.py" "${CMAKE_BINARY_DIR}"
        COMMENT "Patching DW_TAG_unspecified_type for Tiger GDB 6.3.50"
)
target_include_directories(G4Tube PRIVATE "${CMAKE_CURRENT_SOURCE_DIR}/src")

# Populate Info.plist variables and generate Info.plist
set(MACOSX_BUNDLE_EXECUTABLE_NAME "G4Tube")
set(MACOSX_BUNDLE_BUNDLE_NAME "G4Tube")
set(MACOSX_BUNDLE_GUI_IDENTIFIER "com.g4tube.app")
set(MACOSX_BUNDLE_SHORT_VERSION_STRING "0.1.0")
set(MACOSX_BUNDLE_BUNDLE_VERSION "1")
set(MACOSX_BUNDLE_INFO_STRING "G4Tube 0.1.0")
set(MACOSX_BUNDLE_ICON_FILE "")

configure_file(
        "${CMAKE_CURRENT_SOURCE_DIR}/Info.plist.in"
        "${CMAKE_CURRENT_BINARY_DIR}/Info.plist"
        @ONLY
)

# Assemble G4Tube.app bundle structure for Mac OS X 10.4 Tiger
set(APP_BUNDLE_DIR "${CMAKE_CURRENT_BINARY_DIR}/G4Tube.app")

# Regenerate Info.plist and reassemble G4Tube.app whenever Info.plist.in or G4Tube changes
add_custom_command(
        OUTPUT "${APP_BUNDLE_DIR}/Contents/Info.plist"
        "${APP_BUNDLE_DIR}/Contents/MacOS/G4Tube"
        "${APP_BUNDLE_DIR}/Contents/PkgInfo"
        COMMAND ${CMAKE_COMMAND} -E make_directory "${APP_BUNDLE_DIR}/Contents/MacOS"
        COMMAND ${CMAKE_COMMAND} -E make_directory "${APP_BUNDLE_DIR}/Contents/Resources"
        COMMAND ${CMAKE_COMMAND} -E copy "$<TARGET_FILE:G4Tube>" "${APP_BUNDLE_DIR}/Contents/MacOS/G4Tube"
        COMMAND ${CMAKE_COMMAND} -E echo_append "APPL????" > "${APP_BUNDLE_DIR}/Contents/PkgInfo"
        COMMAND sed
        -e "s|@MACOSX_BUNDLE_EXECUTABLE_NAME@|G4Tube|g"
        -e "s|@MACOSX_BUNDLE_BUNDLE_NAME@|G4Tube|g"
        -e "s|@MACOSX_BUNDLE_GUI_IDENTIFIER@|com.g4tube.app|g"
        -e "s|@MACOSX_BUNDLE_SHORT_VERSION_STRING@|0.1.0|g"
        -e "s|@MACOSX_BUNDLE_BUNDLE_VERSION@|1|g"
        -e "s|@MACOSX_BUNDLE_INFO_STRING@|G4Tube 0.1.0|g"
        -e "s|@MACOSX_BUNDLE_ICON_FILE@||g"
        "${CMAKE_CURRENT_SOURCE_DIR}/Info.plist.in" > "${APP_BUNDLE_DIR}/Contents/Info.plist"
        DEPENDS G4Tube "${CMAKE_CURRENT_SOURCE_DIR}/Info.plist.in"
        COMMENT "Assembling G4Tube.app bundle"
        VERBATIM
)

add_custom_target(G4TubeBundle ALL
        DEPENDS "${APP_BUNDLE_DIR}/Contents/Info.plist"
        "${APP_BUNDLE_DIR}/Contents/MacOS/G4Tube"
        "${APP_BUNDLE_DIR}/Contents/PkgInfo"
)

