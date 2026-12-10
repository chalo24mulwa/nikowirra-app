/// WIRRA's Tawk.to live-chat identifiers — must match the values used in
/// the website's own widget (see src/components/TawkWidget.tsx in the
/// WIRA Project repo), found in the Tawk.to dashboard under
/// Administration > Channels > Chat Widget.
///
/// TODO: paste in the actual property/widget ID before this feature works
/// — not available in this codebase, and left unset the chat button hides
/// itself rather than opening a broken link.
const kTawkPropertyId = 'REPLACE_WITH_TAWK_PROPERTY_ID';
const kTawkWidgetId = 'REPLACE_WITH_TAWK_WIDGET_ID';

bool get isTawkConfigured =>
    !kTawkPropertyId.startsWith('REPLACE_') && !kTawkWidgetId.startsWith('REPLACE_');
