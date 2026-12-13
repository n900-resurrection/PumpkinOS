# Ask Hildon to show the PumpkinOS window in portrait (runs on the phone, python2.5).
import time, gtk

root = gtk.gdk.get_default_root_window()
for attempt in range(40):
    found = root.property_get('_NET_CLIENT_LIST')
    for xid in (found and found[2]) or []:
        win = gtk.gdk.window_foreign_new(long(xid))
        if win is None:
            continue
        name = win.property_get('_NET_WM_NAME') or win.property_get('WM_NAME')
        if name and 'Pumpkin' in str(name[2]):
            for prop in ('_HILDON_PORTRAIT_MODE_SUPPORT', '_HILDON_PORTRAIT_MODE_REQUEST'):
                win.property_change(prop, 'CARDINAL', 32, gtk.gdk.PROP_MODE_REPLACE, [1])
            gtk.gdk.flush()
            print 'portrait requested'
            raise SystemExit(0)
    time.sleep(0.5)
print 'window not found'
raise SystemExit(1)
