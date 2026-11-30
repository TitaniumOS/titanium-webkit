// SPDX-FileCopyrightText: 2026 Reion Wong <reionwong@gmail.com>
// SPDX-License-Identifier: BSD-3-Clause

#include "config.h"
#include "WKDisplaySync.h"

#include "DisplayVBlankMonitorTitanium.h"

using namespace WebKit;

void WKDisplaySyncSetClient(const WKDisplaySyncClient* client)
{
    DisplayVBlankMonitorTitanium::setClient(client);
}

void WKDisplaySyncFired()
{
    DisplayVBlankMonitorTitanium::fired();
}
