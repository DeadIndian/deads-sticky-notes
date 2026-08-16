# SPDX-FileCopyrightText: 2026 Dead Indian <gollabharath2007@gmail.com>
# SPDX-License-Identifier: GPL-3.0-or-later

add_definitions(-DTRANSLATION_DOMAIN="plasma_applet_io.github.deadindian.stickynotes")

plasma_add_applet(io.github.deadindian.stickynotes GENERATE_APPLET_CLASS
    QML_SOURCES
        qml/main.qml
        qml/ShortcutMenuItem.qml
        qml/configAppearance.qml
        qml/config.qml
    CPP_SOURCES
        abstractnoteloader.cpp
        documenthandler.cpp
        filesystemnoteloader.cpp
        note.cpp
        noteiconengine.cpp
        notemanager.cpp
        noteshelper.cpp
    RESOURCES
        main.xml
        qml/colorrules.js
        qml/autohide.js
)

target_link_libraries(io.github.deadindian.stickynotes PRIVATE
    Qt::Quick
    KF6::CoreAddons
    KF6::Svg
    KF6::KIOCore
)

if(BUILD_TESTING)
    add_test(
        NAME colorrulestest
        COMMAND Qt6::qmltestrunner -input ${CMAKE_CURRENT_SOURCE_DIR}/tests/tst_colorrules.qml
    )
    add_test(
        NAME autohidetest
        COMMAND Qt6::qmltestrunner -input ${CMAKE_CURRENT_SOURCE_DIR}/tests/tst_autohide.qml
    )
endif()
