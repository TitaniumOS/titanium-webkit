include(GNUInstallDirs)
include(Headers.cmake)
include(Platform/Curl.cmake)
include(Platform/Skia.cmake)
include(ModernMediaControlsGResources.cmake)

if (ENABLE_PDFJS)
    include(PdfJSGResources.cmake)
endif ()

# The network cache keeps its data in GLib buffers instead of the curl backend's.
list(REMOVE_ITEM WebKit_SOURCES
    NetworkProcess/cache/NetworkCacheDataCurl.cpp
    NetworkProcess/cache/NetworkCacheIOChannelCurl.cpp
)

set(WebKit_OUTPUT_NAME titanium-webkit)
set(WebProcess_OUTPUT_NAME TitaniumWebProcess)
set(NetworkProcess_OUTPUT_NAME TitaniumNetworkProcess)

add_definitions(-DLIBDIR="${LIB_INSTALL_DIR}")
add_definitions(-DPKGLIBEXECDIR="${LIBEXEC_INSTALL_DIR}")
add_definitions(-DDATADIR="${CMAKE_INSTALL_FULL_DATADIR}")

list(APPEND WebProcess_SOURCES
    WebProcess/EntryPoint/unix/WebProcessMain.cpp
)
list(APPEND WebProcess_INCLUDE_DIRECTORIES ${WebKit_PRIVATE_INCLUDE_DIRECTORIES})

list(APPEND NetworkProcess_SOURCES
    NetworkProcess/EntryPoint/unix/NetworkProcessMain.cpp
)
list(APPEND NetworkProcess_INCLUDE_DIRECTORIES ${WebKit_PRIVATE_INCLUDE_DIRECTORIES})

list(APPEND WebKit_UNIFIED_SOURCE_LIST_FILES
    "SourcesTitanium.txt"
)

list(APPEND WebKit_SOURCES
    Shared/titanium/NativeWebEventsTitanium.cpp

    UIProcess/API/C/titanium/WKContextSandbox.cpp
    UIProcess/API/C/titanium/WKDisplaySync.cpp
    UIProcess/API/C/titanium/WKDownloadDelegate.cpp
    UIProcess/API/C/titanium/WKHTTPHeaders.cpp
    UIProcess/API/C/titanium/WKMainRunLoop.cpp
    UIProcess/API/C/titanium/WKPagePDF.cpp
    UIProcess/API/C/titanium/WKScreens.cpp
    UIProcess/API/C/titanium/WKSpellChecker.cpp
    UIProcess/API/C/titanium/WKURLSchemeHandler.cpp
    UIProcess/API/C/titanium/WKView.cpp
    UIProcess/API/C/titanium/WKWebsiteDataRecords.cpp

    UIProcess/API/C/playstation/WKRunLoop.cpp

    UIProcess/titanium/AcceleratedBackingStore.cpp
    UIProcess/titanium/TitaniumWebView.cpp
    UIProcess/titanium/DisplayVBlankMonitorTitanium.cpp
    UIProcess/titanium/WebContextMenuProxyTitanium.cpp
    UIProcess/titanium/WebPopupMenuProxyTitanium.cpp
    UIProcess/titanium/PageClientImpl.cpp

    UIProcess/WebsiteData/titanium/WebsiteDataStoreTitanium.cpp
)

list(APPEND WebKit_DERIVED_SOURCES
    ${WebKit_DERIVED_SOURCES_DIR}/ModernMediaControlsGResourceBundle.c
    ${WebKit_DERIVED_SOURCES_DIR}/WebKitResourcesGResourceBundle.c
)

WEBKIT_BUILD_MODERN_MEDIA_CONTROLS_GRESOURCES(${WebKit_DERIVED_SOURCES_DIR})

if (ENABLE_PDFJS)
    list(APPEND WebKit_DERIVED_SOURCES
        ${WebKit_DERIVED_SOURCES_DIR}/PdfJSGResourceBundle.c
        ${WebKit_DERIVED_SOURCES_DIR}/PdfJSGResourceBundleExtras.c
    )

    WEBKIT_BUILD_PDFJS_GRESOURCES(${WebKit_DERIVED_SOURCES_DIR})
endif ()

set(WebKitResources "")
list(APPEND WebKitResources
  "        <file alias='images/missingImage@2x'>missingImage@2x.png</file>\n"
  "        <file alias='images/missingImage@3x'>missingImage@3x.png</file>\n"
  "        <file alias='images/missingImage'>missingImage.png</file>\n"
  "        <file alias='images/panIcon'>panIcon.png</file>\n"
  "        <file alias='images/textAreaResizeCorner@2x'>textAreaResizeCorner@2x.png</file>\n"
  "        <file alias='images/textAreaResizeCorner'>textAreaResizeCorner.png</file>\n"
)

if (ENABLE_WEB_AUDIO)
    list(APPEND WebKitResources
        "        <file alias=\"audio/Composite\">Composite.wav</file>\n"
    )
endif ()

# WebCore looks its images and audio up under WPE's resource path.
file(WRITE ${WebKit_DERIVED_SOURCES_DIR}/WebKitResourcesGResourceBundle.xml
    "<?xml version=1.0 encoding=UTF-8?>\n"
    "<gresources>\n"
    "    <gresource prefix=\"/org/webkitwpe/resources\">\n"
    ${WebKitResources}
    "    </gresource>\n"
    "</gresources>\n"
)

GLIB_COMPILE_RESOURCES(
    OUTPUT        ${WebKit_DERIVED_SOURCES_DIR}/WebKitResourcesGResourceBundle.c
    SOURCE_XML    ${WebKit_DERIVED_SOURCES_DIR}/WebKitResourcesGResourceBundle.xml
    RESOURCE_DIRS ${CMAKE_SOURCE_DIR}/Source/WebCore/Resources
                  ${CMAKE_SOURCE_DIR}/Source/WebCore/platform/audio/resources
)

list(APPEND WebKit_SERIALIZATION_IN_FILES
    Shared/glib/AvailableInputDevices.serialization.in
    Shared/glib/DMABufBufferAttributes.serialization.in
    Shared/glib/InputMethodState.serialization.in
    Shared/glib/RenderProcessInfo.serialization.in
    Shared/glib/RendererBufferFormat.serialization.in
    Shared/glib/RendererBufferTransportMode.serialization.in
    Shared/glib/SelectionData.serialization.in
    Shared/glib/SystemSettings.serialization.in
)

if (USE_GBM)
    list(APPEND WebKit_SERIALIZATION_IN_FILES
        Shared/gbm/DRMDevice.serialization.in
    )
endif ()

list(APPEND WebKit_MESSAGES_IN_FILES
    UIProcess/glib/AcceleratedBackingStore

    WebProcess/WebPage/CoordinatedGraphics/AcceleratedSurface

    WebProcess/glib/SystemSettingsManager
)

list(APPEND WebKit_PRIVATE_INCLUDE_DIRECTORIES
    "${WEBKIT_DIR}/Platform/IPC/unix"
    "${WEBKIT_DIR}/Platform/classifier"
    "${WEBKIT_DIR}/Platform/generic"
    "${WEBKIT_DIR}/Shared/API/c/titanium"
    "${WEBKIT_DIR}/Shared/titanium"
    "${WEBKIT_DIR}/Shared/glib"
    "${WEBKIT_DIR}/UIProcess/API/C/titanium"
    "${WEBKIT_DIR}/UIProcess/API/C/glib"
    "${WEBKIT_DIR}/UIProcess/API/C/playstation"
    "${WEBKIT_DIR}/UIProcess/CoordinatedGraphics"
    "${WEBKIT_DIR}/UIProcess/Launcher/glib"
    "${WEBKIT_DIR}/UIProcess/titanium"
    "${WEBKIT_DIR}/UIProcess/glib"
    "${WEBKIT_DIR}/UIProcess/linux"
    "${WEBKIT_DIR}/WebProcess/WebPage/CoordinatedGraphics"
    "${WEBKIT_DIR}/WebProcess/WebPage/glib"
    "${WEBKIT_DIR}/WebProcess/glib"
)

list(APPEND WebKit_PUBLIC_FRAMEWORK_HEADERS
    Shared/API/c/titanium/WKBaseTitanium.h
    Shared/API/c/titanium/WKEventTitanium.h

    UIProcess/API/C/titanium/WKContentWorld.h
    UIProcess/API/C/titanium/WKContextSandbox.h
    UIProcess/API/C/titanium/WKDisplaySync.h
    UIProcess/API/C/titanium/WKDownloadDelegate.h
    UIProcess/API/C/titanium/WKHTTPHeaders.h
    UIProcess/API/C/titanium/WKMainRunLoop.h
    UIProcess/API/C/titanium/WKPagePDF.h
    UIProcess/API/C/titanium/WKPasteboard.h
    UIProcess/API/C/titanium/WKScreens.h
    UIProcess/API/C/titanium/WKSpellChecker.h
    UIProcess/API/C/titanium/WKURLSchemeHandler.h
    UIProcess/API/C/titanium/WKView.h
    UIProcess/API/C/titanium/WKViewClient.h
    UIProcess/API/C/titanium/WKWebsiteDataRecords.h

    UIProcess/API/C/playstation/WKRunLoop.h
)

list(APPEND WebKit_LIBRARIES
    GLib::GioUnix
    GLib::Module
    XkbCommon::XkbCommon
)

if (USE_GBM)
    list(APPEND WebKit_LIBRARIES GBM::GBM)
endif ()

if (ENABLE_BUBBLEWRAP_SANDBOX)
    list(APPEND WebKit_LIBRARIES Libseccomp::Libseccomp)
endif ()

if (USE_GSTREAMER)
    list(APPEND WebKit_SYSTEM_INCLUDE_DIRECTORIES
        ${GSTREAMER_INCLUDE_DIRS}
        ${GSTREAMER_AUDIO_INCLUDE_DIRS}
        ${GSTREAMER_PBUTILS_INCLUDE_DIRS}
        ${GSTREAMER_VIDEO_INCLUDE_DIRS}
    )
    list(APPEND WebKit_LIBRARIES
        ${GSTREAMER_LIBRARIES}
    )
endif ()

configure_file(titanium-webkit.pc.in ${CMAKE_BINARY_DIR}/titanium-webkit.pc @ONLY)
install(FILES "${CMAKE_BINARY_DIR}/titanium-webkit.pc"
    DESTINATION "${LIB_INSTALL_DIR}/pkgconfig"
)

install(DIRECTORY "${WebKit_FRAMEWORK_HEADERS_DIR}/WebKit"
    DESTINATION "${CMAKE_INSTALL_FULL_INCLUDEDIR}/titanium-webkit"
    FILES_MATCHING PATTERN "*.h"
)
install(DIRECTORY "${JavaScriptCore_FRAMEWORK_HEADERS_DIR}/JavaScriptCore"
    DESTINATION "${CMAKE_INSTALL_FULL_INCLUDEDIR}/titanium-webkit"
    FILES_MATCHING PATTERN "*.h"
)
