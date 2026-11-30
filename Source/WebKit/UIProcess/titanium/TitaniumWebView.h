// SPDX-FileCopyrightText: 2026 Reion Wong <reionwong@gmail.com>
// SPDX-License-Identifier: BSD-3-Clause

#pragma once

#include "APIClient.h"
#include "APIObject.h"
#include "WKEventTitanium.h"
#include "WKViewClient.h"
#include <WebCore/ActivityState.h>
#include <WebCore/IntSize.h>
#include <wtf/OptionSet.h>
#include <wtf/TZoneMalloc.h>
#include <wtf/unix/UnixFileDescriptor.h>

namespace API {
template<> struct ClientTraits<WKViewClientBase> {
    typedef std::tuple<WKViewClientV0, WKViewClientV1> Versions;
};
}

namespace API {
class PageConfiguration;
}

namespace WebCore {
class Cursor;
class ShareableBitmap;
class SelectionData;
enum class DragOperation : uint8_t;
}

namespace WebKit {

class AcceleratedBackingStore;
class NativeWebWheelEvent;
class PageClientImpl;
class WebContextMenuProxyTitanium;
class WebPopupMenuProxyTitanium;
struct WebPopupItem;
class WebPageProxy;

class TitaniumWebView final : public API::ObjectImpl<API::Object::Type::View> {
    WTF_MAKE_TZONE_ALLOCATED(TitaniumWebView);
public:
    static Ref<TitaniumWebView> create(const API::PageConfiguration&, const WebCore::IntSize&);
    virtual ~TitaniumWebView();

    void setClient(const WKViewClientBase*);
    const WKViewClientV1& client() const { return m_client.client(); }

    WebPageProxy& page() { return *m_page; }

    void setSize(const WebCore::IntSize&);
    const WebCore::IntSize& size() const { return m_size; }
    void setDeviceScaleFactor(double);
    void setDarkAppearance(bool);
    bool darkAppearance() const { return m_darkAppearance; }

    void setActivityState(WebCore::ActivityState, bool);
    OptionSet<WebCore::ActivityState> activityState() const { return m_activityState; }

    void sendMouseEvent(const WKMouseEvent&);
    void sendWheelEvent(const WKWheelEvent&);
    void sendKeyboardEvent(const WKKeyboardEvent&);
    void sendTouchEvent(const ::WKTouchEvent&);

    void frameDisplayed();
    void releaseBuffer(uint64_t bufferIdentifier, UnixFileDescriptor&& releaseFence);

    void popupMenuItemSelected(int32_t index);
    void contextMenuItemSelected(int32_t index);

    void setComposition(const String&, unsigned cursor);
    void confirmComposition(const String&);
    void cancelComposition();

    void dragEntered(const WKViewDragData&, const WebCore::IntPoint&, uint32_t operations);
    void dragUpdated(const WKViewDragData&, const WebCore::IntPoint&, uint32_t operations);
    void dragExited(const WKViewDragData&, const WebCore::IntPoint&, uint32_t operations);
    void performDrag(const WKViewDragData&, const WebCore::IntPoint&, uint32_t operations);
    uint32_t dragOperation() const;
    void dragSourceEnded(const WebCore::IntPoint&, uint32_t operation);

    void requestExitFullScreen();
    bool isFullScreen() const { return m_isFullScreen; }

    // Called by PageClientImpl.
    void updateAcceleratedSurface(uint64_t surfaceID);
    void setCursor(const WebCore::Cursor&);
    void setInputMethodEnabled(bool);
    void selectionDidChange();
    bool showPopupMenu(WebPopupMenuProxyTitanium&, const WebCore::IntRect&, const Vector<WebPopupItem>&, int32_t selectedIndex);
    void hidePopupMenu(WebPopupMenuProxyTitanium&);
    void showContextMenu(WebContextMenuProxyTitanium&, const Vector<uint32_t>& depths, const WebCore::IntPoint&);
    void toolTipChanged(const String&);
    void wheelEventNotHandled(const NativeWebWheelEvent&);
    void contentsSizeChanged(const WebCore::IntSize&);
    void underPageBackgroundColorChanged();
    void enterFullScreen(CompletionHandler<void(bool)>&&);
    void exitFullScreen(CompletionHandler<void()>&&);
    void closeFullScreenManager();
    void startDrag(WebCore::SelectionData&&, OptionSet<WebCore::DragOperation>, RefPtr<WebCore::ShareableBitmap>&&, WebCore::IntPoint&& hotspot);

private:
    TitaniumWebView(const API::PageConfiguration&, const WebCore::IntSize&);

    class ViewClient : public API::Client<WKViewClientBase> {
    public:
        explicit ViewClient(const WKViewClientBase* client) { initialize(client); }
        const WKViewClientV1& client() const { return m_client; }
    };

    std::unique_ptr<PageClientImpl> m_pageClient;
    RefPtr<WebPageProxy> m_page;
    ViewClient m_client { nullptr };
    WebCore::IntSize m_size;
    OptionSet<WebCore::ActivityState> m_activityState;
    bool m_isFullScreen { false };
    bool m_darkAppearance { false };
    bool m_inputMethodEnabled { false };
    RefPtr<WebPopupMenuProxyTitanium> m_popupMenu;
    RefPtr<WebContextMenuProxyTitanium> m_contextMenu;
    Ref<AcceleratedBackingStore> m_backingStore;
};

} // namespace WebKit

SPECIALIZE_TYPE_TRAITS_BEGIN(WebKit::TitaniumWebView)
static bool isType(const API::Object& object) { return object.type() == API::Object::Type::View; }
SPECIALIZE_TYPE_TRAITS_END()
