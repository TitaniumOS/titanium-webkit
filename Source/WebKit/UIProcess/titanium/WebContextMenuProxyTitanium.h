// SPDX-FileCopyrightText: 2026 Reion Wong <reionwong@gmail.com>
// SPDX-License-Identifier: BSD-3-Clause

#pragma once

#if ENABLE(CONTEXT_MENUS)

#include "WebContextMenuItemData.h"
#include "WebContextMenuProxy.h"

namespace WebKit {

class TitaniumWebView;

class WebContextMenuProxyTitanium final : public WebContextMenuProxy {
public:
    static Ref<WebContextMenuProxyTitanium> create(WebPageProxy& page, TitaniumWebView& view, FrameInfoData&& frameInfo, ContextMenuContextData&& context, const UserData& userData)
    {
        return adoptRef(*new WebContextMenuProxyTitanium(page, view, WTF::move(frameInfo), WTF::move(context), userData));
    }

    // Items in the order the client sees them, submenus flattened.
    const Vector<WebContextMenuItemData>& items() const LIFETIME_BOUND { return m_items; }
    void itemSelected(int32_t index);

private:
    WebContextMenuProxyTitanium(WebPageProxy&, TitaniumWebView&, FrameInfoData&&, ContextMenuContextData&&, const UserData&);

    void showContextMenuWithItems(Vector<Ref<WebContextMenuItem>>&&) final;

    TitaniumWebView& m_view;
    Vector<WebContextMenuItemData> m_items;
    Vector<uint32_t> m_depths;
};

} // namespace WebKit

#endif // ENABLE(CONTEXT_MENUS)
