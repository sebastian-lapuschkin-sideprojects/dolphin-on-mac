# Standalone build of KDE's thumbnail KIO worker (kio-extras 26.08.3) for macOS.
# The sources are those of kio-extras 26.08.3 (thumbnail/), with one change in thumbnail.cpp marked
# "dolphin-on-mac": the worker sets up the bundled Breeze icon theme, which folder previews need.
# The thumbnail plugins themselves (thumbcreator) stay those of the kio-extras package from Craft.
cmake_minimum_required(VERSION 3.20)
project(kio_thumbnail_macos LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(ECM 6.0 REQUIRED NO_MODULE)
set(CMAKE_MODULE_PATH ${ECM_MODULE_PATH})

include(KDEInstallDirs)
include(KDECMakeSettings)
include(KDECompilerSettings NO_POLICY_SCOPE)
include(ECMQtDeclareLoggingCategory)

find_package(Qt6 REQUIRED COMPONENTS Core Gui Widgets)
find_package(KF6 REQUIRED COMPONENTS KIO I18n CoreAddons Config IconThemes)

add_definitions(-DTRANSLATION_DOMAIN=\"kio6_thumbnail\")
remove_definitions(-DQT_NO_CAST_FROM_ASCII)

add_library(kio_thumbnail MODULE)
set_target_properties(kio_thumbnail PROPERTIES OUTPUT_NAME "thumbnail")
target_sources(kio_thumbnail PRIVATE thumbnail.cpp imagefilter.cpp)

ecm_qt_declare_logging_category(kio_thumbnail
    HEADER thumbnail-logsettings.h
    IDENTIFIER KIO_THUMBNAIL_LOG
    CATEGORY_NAME kf.kio.workers.thumbnail
    DESCRIPTION "KIO thumbnail")

target_link_libraries(kio_thumbnail PUBLIC Qt6::Widgets KF6::CoreAddons KF6::KIOCore KF6::KIOGui KF6::I18n KF6::ConfigCore KF6::IconThemes)
set_target_properties(kio_thumbnail PROPERTIES LIBRARY_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin/kf6/kio")
